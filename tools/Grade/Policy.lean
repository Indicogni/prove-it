-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Grade.Lint
/-!
# Grade.Policy
Check 12, the tactic and construct policy (AUTHORING §3.7, §8.5). Runs in the CLI process on the
graded worker output (learner part only), against the generated registries and path lists:

* every `WTactic` matches a registry entry (kind plus `TacticPredicate.admits`, every config item
  listed) that is `availableOnEveryPath` at the item's lesson, after `tactics_deny`; structural
  kinds are always allowed; an unknown kind fails "unknown to the course registry"; an unlisted
  config item fails "this option is not available yet";
* every `WSyntaxNode` kind and every library constant (`WConstant` the file does not declare) has
  a construct entry introduced on every path through the lesson, unless `search = true` (library
  constants only); an unregistered library constant fails "not introduced in the course yet";
* a lesson on no path is an authoring error;
* only the lines the learner writes are policed (`ranges`, from `learnerRanges`): supplied
  definitions and the statement headers the starter keeps are course text.
Owner: GRADE builder (the registries' generation is the CLI builder's `dev tactics`/`dev constructs`).
-/

namespace Grade
open Common

structure PolicyInput where
  /-- The item's lesson (`NN-LL`). -/
  lesson : String
  paths : Array PathList
  tactics : TacticRegistry
  constructs : ConstructRegistry
  structural : StructuralKinds
  cfg : CheckConfig
  /-- Inclusive line ranges the learner wrote (`learnerRanges`); `none`: every learner-part line.
  Supplied text (definitions, statement headers the starter keeps) is the course's, not policed. -/
  ranges : Option (Array (Nat × Nat)) := none
  /-- The learner file's lines, to quote the source of a refused construct (empty: kinds only). -/
  source : Array String := #[]
  /-- Inclusive line ranges of the `helpers` region's body, where `@[simp]` and `@[grind]` on the
  learner's own declarations are always allowed (§7.6). -/
  helpers : Array (Nat × Nat) := #[]

/-- The body lines of the `helpers` region of a learner file (empty when it has none or the
markers are damaged). -/
def helperRanges (learner : String) : Array (Nat × Nat) :=
  match Gap.scan learner with
  | .ok s => (s.regions.filter (·.kind == .helpers)).map fun r => (r.openLine + 1, r.closeLine - 1)
  | .error _ => #[]

/-- Term forms whose keyword is scheduled as a tactic (§4.3 04-04): the term `have … := …; e`
and `suffices … from …` are introduced with the `have` and `suffices` tactics (red-team round 2:
they were refused as "not part of the course yet"). -/
def termFormTactic : List (String × String) :=
  [("Lean.Parser.Term.have", "have"), ("Lean.Parser.Term.suffices", "suffices")]

/-- Node kinds that make up an attribute list (`@[simp]`); they are judged by attribute name. -/
def isAttributeKind (k : String) : Bool :=
  k == "Lean.Parser.Term.attributes" || k == "Lean.Parser.Term.attrInstance" ||
    k == "Lean.Parser.Term.attrKind" || k.startsWith "Lean.Parser.Attr."

/-- The lines the learner writes: each GAP region's body in the learner file, minus the leading
header lines the challenge keeps for that region (`Gap.reconstructChallenge`). -/
def learnerRanges (learner challenge : Gap.GapScan) : Array (Nat × Nat) :=
  learner.regions.map fun r =>
    let kept := match challenge.regions.find? (·.id == r.id) with
      | some cr => (challenge.body cr).filter (!Gap.isPlaceholder ·)
      | none => #[]
    let body := learner.body r
    let h := if body.extract 0 kept.size == kept then kept.size else 0
    (r.openLine + 1 + h, r.closeLine - 1)

/-- The source at a range, on one line, at most 40 characters (`none` without source). -/
def quoteAt (src : Array String) (r : Range) : Option String := do
  let line ← src[r.line - 1]?
  let t := Text.trim ((line.drop r.col).toString)
  let t := if r.endLine == r.line && r.endCol > r.col then Text.trim ((t.take (r.endCol - r.col)).toString) else t
  guard !t.isEmpty
  return if t.length > 40 then (t.take 40).toString ++ "…" else t

/-- The lessons that introduce an entry, for "introduced in …". -/
def introLessons (is : Array Intro) : String :=
  ", ".intercalate ((is.map (·.lesson)).toList.eraseDups)

/-- Why something introduced by `is` cannot be used at the item's lesson: introduced later, or
introduced earlier on some paths but skipped by others (red-team round 2: "`let` is not
available yet at 05-06: it is introduced in 02-06" read as a contradiction; the Essentials path
skips 02-06). -/
def notYet (inp : PolicyInput) (is : Array Intro) : String :=
  let missing := ((pathsThrough inp.paths inp.lesson).filter (!availableOn · is inp.lesson)).map (·.name)
  let names := missing.toList.eraseDups
  let earlier := is.all fun i => i.lesson < inp.lesson
  if earlier && !names.isEmpty then
    let list := match names.reverse with
      | last :: (rest@(_ :: _)) => s!"{", ".intercalate rest.reverse} and {last}"
      | _ => ", ".intercalate names
    s!"is introduced in {introLessons is}, which the {list} path{if names.length == 1 then "" else "s"} through lesson {inp.lesson} {if names.length == 1 then "does" else "do"} not include, so it cannot be used here"
  else s!"is not available yet at lesson {inp.lesson}: it is introduced in {introLessons is}"

/-- What to write instead of a construct the item's lesson cannot use, when an earlier construct
does the same job. -/
def termAlternative : String → Option String
  | "let-term" => some "a term `have h : T := v; e` (introduced in 04-04) does the same job here"
  | _ => none

/-- Why one tactic node is refused, or `none`. -/
def tacticProblem (inp : PolicyInput) (t : WTactic) : Option String :=
  let avail (e : TacticEntry) := inp.cfg.tacticsAllow.contains e.id ||
    availableOnEveryPath inp.paths e.introducedBy inp.lesson
  let entries := inp.tactics.entries.filter fun e =>
    e.kind == t.kind && !inp.cfg.tacticsDeny.any (fun d => d == e.id || d == e.kind)
  let open_ := entries.filter avail
  let noConfig := { t.shape with config := #[] }
  if inp.structural.kinds.contains t.kind then none
  else if !inp.tactics.entries.any (·.kind == t.kind) then
    some s!"`{t.text}` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here"
  else if entries.isEmpty then some s!"`{t.text}` is not allowed in this exercise"
  else if open_.any (·.predicate.admits t.shape) then none
  else if open_.any (·.predicate.admits noConfig) then
    let bad := t.shape.config.filter fun c => !open_.any (·.predicate.config.contains c)
    some s!"this option is not available yet: `{", ".intercalate bad.toList}` in `{t.text}`"
  else if entries.any (·.predicate.admits t.shape) then
    some s!"`{t.text}` {notYet inp (entries.flatMap (·.introducedBy))}"
  else some s!"this form of `{t.text}` is not available yet"

/-- Did the file itself add `k` (a supplied definition, a locked theorem, the learner's own
helper, a constructor or recursor of a supplied type), rather than import it? Decided by the
worker from the environment (`WConstant.inFile`), never by name: a learner declaration
`theorem _root_.Classical …` is a prefix of every `Classical.*` library lemma (regression red
team). -/
def localConstant (k : WConstant) : Bool := k.inFile

/-- Identifier-like words of a source line, with its `--` comment removed. -/
def lineWords (l : String) : Array String :=
  let code := (l.splitOn "--").headD l
  let ok := fun (ch : Char) => ch.isAlphanum || ch == '_' || ch == '\'' || ch == '.' || ch == '!' || ch == '?' || ch.val > 127
  (((code.split (fun ch => !ok ch)).toList.map (·.toString)).filter (!·.isEmpty)).toArray

#guard lineWords "  exact announceRule hMerge hDeploy -- not hStaged" == #["exact", "announceRule", "hMerge", "hDeploy"]
#guard (Text.splitLines (Text.blankCommentsAndStrings "exact h /- hDeploy -/ x\n/-\n hDeploy\n-/ y \"hDeploy\"")).flatMap lineWords ==
  #["exact", "h", "x", "y"]

/-- The skill checks of an item (open-04-gate-skill-checks), on the learner's regions only:
`(decl, line, message)` per problem. -/
def skillProblems (inp : PolicyInput) (w : WorkerOutput) (mine : Part → Range → Bool) :
    Array (String × Nat × String) := Id.run do
  let cfg := inp.cfg
  let short := fun (d : String) => (d.splitOn ".").getLastD d
  let kindOf := fun (x : String) => ((inp.constructs.entries.find? (·.id == x)).bind (·.kind)).getD x
  let nodes := w.syntaxNodes.filter fun n => mine n.part n.range
  let tacs := w.tactics.filter fun t => mine t.part t.range
  let mut out := #[]
  -- constructs refused in the item, or in one theorem
  for n in nodes do
    let denied := (cfg.constructsDeny ++ (cfg.constructsDenyByName.filter (nameMatches ·.1 n.decl)).flatMap (·.2))
    if let some d := denied.find? (kindOf · == n.kind) then
      let what := (quoteAt inp.source n.range).map (s!"`{·}`") |>.getD s!"`{d}`"
      out := out.push (n.decl, n.range.line, s!"{what} (`{d}`) is not allowed in this exercise")
  -- term-only theorems: no `by`, no tactic
  for thm in cfg.termOnly do
    let bys := (nodes.filter fun n => nameMatches thm n.decl && n.kind == "Lean.Parser.Term.byTactic").map (·.range.line)
    let ts := (tacs.filter fun t => nameMatches thm t.decl).map (·.range.line)
    if let some l := (bys ++ ts).toList.min? then
      out := out.push (thm, l, s!"`{short thm}` asks for a term: write your part without `by` and without tactics")
  -- required tactics, per theorem: an occurrence inside `try`, `first`, `repeat`, `any_goals`,
  -- `all_goals`, `<|>` or `iterate` may never run, so it does not count (regression red team)
  let mayNotRun := fun (k : String) => ["Try", "first", "Repeat", "Goals", "<|>", "terate"].any fun w => (k.splitOn w).length > 1
  let before := fun (a b c d : Nat) => a < c || (a == c && b ≤ d)
  let inside := fun (r o : Range) => before o.line o.col r.line r.col && before r.endLine r.endCol o.endLine o.endCol && r != o
  -- and a tactic Lean never ran does not count either: `exact h <;> constructor` writes
  -- `constructor` but runs it on no goal (regression red team 2)
  let runs := fun (t : WTactic) => t.ran && !tacs.any fun (o : WTactic) => mayNotRun o.kind && inside t.range o.range
  for (thm, ids) in cfg.tacticsRequire do
    for id in ids do
      let kinds := (inp.tactics.entries.filter fun e => e.id == id || e.kind == id).map (·.kind)
      unless tacs.any fun t => nameMatches thm t.decl && (kinds.contains t.kind || t.kind == id) && runs t do
        let line := ((w.decls.find? (nameMatches thm ·.name)).bind (·.range)).map (·.line) |>.getD 0
        out := out.push (thm, line, s!"`{short thm}` must use `{id}` in your part of its proof; this exercise practises that move")
  -- a single tactic, per theorem
  for thm in cfg.oneTactic do
    let ts := tacs.filter fun t => nameMatches thm t.decl && !inp.structural.kinds.contains t.kind
    if ts.size != 1 then
      let at? : Option WTactic := ts[1]? <|> ts[0]?
      out := out.push (thm, (at?.map (·.range.line)).getD 0,
        s!"`{short thm}` asks for one tactic that closes the goal on its own; your part has {ts.size}")
  -- names the learner's part of a theorem must use
  let declLines := fun (thm : String) =>
    match (w.decls.find? (nameMatches thm ·.name)).bind (·.range) with
    | some r => (inp.ranges.getD #[(0, inp.source.size)]).flatMap fun (a, b) =>
        ((List.range (b + 1 - a)).map (· + a)).toArray.filter fun l => r.line ≤ l && l ≤ r.endLine
    | none => #[]
  for (thm, names) in cfg.namesUsed do
    let ls := declLines thm
    -- the learner's lines of the theorem as one text, comments and string literals blanked (a name
    -- in a comment is not a use: regression red team; nor is one in a string, `have _ := "hq"`:
    -- regression red team 2)
    let words := ((Text.blankCommentsAndStrings ("\n".intercalate (ls.toList.map fun l => inp.source[l - 1]?.getD ""))).splitOn "\n").toArray.flatMap lineWords
    for n in names do
      unless words.contains n do
        out := out.push (thm, (ls[0]?).getD 0, s!"`{short thm}` must use `{n}` in your part of its proof (the step the exercise sets up); rebuilding the same fact another way skips the skill")
  -- local declarations a theorem may not cite, directly or through a learner helper
  for (thm, forbidden) in cfg.forbidLocal do
    let cites := fun (d : String) => (w.constants.filter fun k => mine k.part k.range && k.inFile && k.decl == d).map (·.name)
    let mut seen : Array String := #[]
    let mut todo := ((w.decls.filter (nameMatches thm ·.name)).map (·.name))
    let mut fuel := 200
    while fuel > 0 && !todo.isEmpty do
      fuel := fuel - 1
      let d := todo.back!
      todo := todo.pop
      if seen.contains d then continue
      seen := seen.push d
      todo := todo ++ cites d
    for f in forbidden do
      if let some hit := seen.find? (nameMatches f ·) then
        let k? := w.constants.find? fun k => k.name == hit && mine k.part k.range
        out := out.push (thm, (k?.map (·.range.line)).getD 0,
          s!"`{short thm}` may not use `{short f}` (directly or through a helper): this exercise asks you to prove the step yourself")
  return out

/-- Check 12 on the learner part of `w`. -/
def checkPolicy (inp : PolicyInput) (w : WorkerOutput) : Array Finding := Id.run do
  if (pathsThrough inp.paths inp.lesson).isEmpty then
    return #[Finding.mk' .policy .fail s!"course problem: lesson {inp.lesson} is on no path, so its policy cannot be decided"]
  let avail (is : Array Intro) := availableOnEveryPath inp.paths is inp.lesson
  let mine (p : Part) (r : Range) := p == .learner &&
    (inp.ranges.map (·.any fun (a, b) => a ≤ r.line && r.line ≤ b)).getD true
  let mut raw : Array (String × Nat × String) := #[]   -- decl, line, message
  for t in w.tactics.filter (fun t => mine t.part t.range) do
    if let some m := tacticProblem inp t then raw := raw.push (t.decl, t.range.line, m)
  -- one line per use: of the refused construct nodes on one line, only the outermost is named
  let mut seenLines : Array Nat := #[]
  let nodes := (w.syntaxNodes.filter (fun n => mine n.part n.range)).qsort fun a b =>
    a.range.line < b.range.line || (a.range.line == b.range.line && a.range.col < b.range.col)
  for n in nodes do
    if inp.structural.kinds.contains n.kind || inp.tactics.entries.any (·.kind == n.kind) then continue
    if seenLines.contains n.range.line then continue
    -- attributes, by name: `@[simp]`/`@[grind]` in the helpers region (§7.6), else the schedule
    if isAttributeKind n.kind then
      let names := attrNames (inp.source[n.range.line - 1]?.getD "")
      let inHelpers := inp.helpers.any fun (a, b) => a ≤ n.range.line && n.range.line ≤ b
      if inHelpers && !names.isEmpty && names.all (["simp", "grind"].contains ·) then continue
      -- §7.6: attributes on the learner's own lemmas are allowed early only in a helpers region
      let rule := if ["simp", "grind"].any names.contains then
          (if inp.helpers.isEmpty then " (`@[simp]` and `@[grind]` on your own lemmas are allowed earlier only in a `helpers` region, and this file has none)"
           else " (`@[simp]` and `@[grind]` on your own lemmas are allowed earlier only inside the `helpers` region)") else ""
      let bad := names.filterMap fun a =>
        match inp.constructs.entries.find? (·.id == s!"attr-{a}") with
        | some e => if avail e.introducedBy then none
          else some s!"`@[{a}]` is not available yet at lesson {inp.lesson}: it is introduced in {introLessons e.introducedBy}{rule}"
        | none => some s!"`@[{a}]` is not part of the course yet, so it cannot be used here{rule}"
      if names.isEmpty || !bad.isEmpty then
        seenLines := seenLines.push n.range.line
        for m in (if bad.isEmpty then #["this attribute is not part of the course yet, so it cannot be used here"] else bad) do
          raw := raw.push (n.decl, n.range.line, m)
      continue
    -- a term form introduced with the tactic of the same keyword
    if let some (_, tid) := termFormTactic.find? (·.1 == n.kind) then
      let es := inp.tactics.entries.filter (·.id == tid)
      if es.any (avail ·.introducedBy) then continue
      if !es.isEmpty then
        seenLines := seenLines.push n.range.line
        raw := raw.push (n.decl, n.range.line, s!"`{tid}` {notYet inp (es.flatMap (·.introducedBy))}")
        continue
    let es := inp.constructs.entries.filter (·.kind == some n.kind)
    if !es.isEmpty && es.any (avail ·.introducedBy) then continue
    seenLines := seenLines.push n.range.line
    let what := match quoteAt inp.source n.range with
      | some q => s!"`{q}`"
      | none => s!"the construct `{n.kind}`"
    match es with
    | #[] =>
      let alt := if n.kind == "Lean.Parser.Term.dotIdent" then
          -- the constant the leading-dot name resolved to, from the worker's constants
          match w.constants.find? (fun k => k.range.line == n.range.line && k.range.col ≤ n.range.col + 1 &&
              n.range.col ≤ k.range.col) with
          | some k => s!"; write the full name `{k.name}` instead of {what}"
          | none => s!"; write the full name instead of {what} (for example `Or.inl` for `.inl`)"
        else ""
      raw := raw.push (n.decl, n.range.line, s!"{what} is not part of the course yet, so it cannot be used here (construct `{n.kind}`){alt}")
    | es =>
      let named := if what == s!"`{es[0]!.id}`" then what else s!"{what} (`{es[0]!.id}`)"
      let alt := match termAlternative es[0]!.id with
        | some a => s!"; {a}"
        | none => ""
      raw := raw.push (n.decl, n.range.line, s!"{named} {notYet inp (es.flatMap (·.introducedBy))}{alt}")
  unless inp.cfg.search do
    for k in w.constants.filter (fun k => mine k.part k.range) do
      let es := inp.constructs.entries.filter (·.constant == some k.name)
      if es.isEmpty then
        -- a constant the file declares (a supplied definition, a locked theorem, the learner's
        -- own helper, a constructor of a supplied type) is not a library constant, and the
        -- `And.left` behind `(e).1` is the projection construct, policed by its own kind
        if localConstant k then continue
        if w.syntaxNodes.any fun n => n.kind == "fieldIdx" && n.range == k.range then continue
        -- a library lemma the course has not introduced (chapter 05: `not_or`, `and_or_left`
        -- proved gate laws in one line, open-05-library-constants)
        raw := raw.push (k.decl, k.range.line, s!"`{k.name}` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced")
      else unless es.any (avail ·.introducedBy) do
        raw := raw.push (k.decl, k.range.line, s!"`{k.name}` is not available yet at lesson {inp.lesson}; it is introduced later")
  raw := raw ++ skillProblems inp w mine
  let mut fs := #[]
  for (d, l, m) in raw do
    unless fs.any (fun (f : Finding) => f.line == some l && f.message == m) do
      fs := fs.push (Finding.mk' .policy .fail m (decl := if d.isEmpty then none else some d) (line := some l))
  -- a file whose learner lines hold no tactic (a value item, a term) is within the construct policy
  let what := if w.tactics.any (fun t => mine t.part t.range && !inp.structural.kinds.contains t.kind) then "tactics" else "constructs"
  if fs.isEmpty then fs := #[Finding.mk' .policy .pass s!"{what} within the {inp.lesson} policy"]
  return fs

private def entry (id kind : String) (lesson : String) (config : Array String := #[]) : TacticEntry :=
  { id, kind, predicate := { TacticPredicate.any with config }, package := "core",
    introducedBy := #[{ path := "*", lesson }], meaning := "", territory := "", fails := "",
    versionScoped := false, demo := "" }
private def tac (kind text : String) (config : Array String := #[]) : WTactic :=
  { decl := "T.t", kind, range := ⟨3, 2, 3, 9⟩, text, shape := { TacticShape.plain with config },
    part := .learner }
private def inp0 : PolicyInput :=
  { lesson := "05-02", paths := #[{ name := "software", lessons := #["05-01", "05-02", "23-05"] }],
    tactics := { v := 1, toolchain := "", package := "core", entries := #[entry "exact" "exact" "05-01",
      entry "omega" "omega" "23-05", entry "decide" "decide" "05-01", entry "decide-kernel" "decide" "23-05" #["+kernel"]] },
    constructs := { v := 1, toolchain := "", package := "core", entries := #[] },
    structural := { v := 1, toolchain := "", kinds := #["seq"] }, cfg := { expect := .pass } }
private def statuses (inp : PolicyInput) (ts : Array WTactic) : Array Status :=
  (checkPolicy inp { (default : WorkerOutput) with tactics := ts }).map (·.status)

#guard statuses inp0 #[tac "exact" "exact h", tac "seq" "x", tac "decide" "decide"] == #[.pass]
#guard statuses inp0 #[tac "omega" "omega"] == #[.fail]
#guard statuses inp0 #[tac "simp" "simp"] == #[.fail]
#guard (checkPolicy inp0 { (default : WorkerOutput) with tactics := #[tac "decide" "decide +kernel" #["+kernel"]] }).map (·.message) ==
  #["this option is not available yet: `+kernel` in `decide +kernel`"]
#guard statuses { inp0 with cfg := { expect := .pass, tacticsDeny := #["exact"] } } #[tac "exact" "exact h"] == #[.fail]
#guard statuses { inp0 with lesson := "23-05" } #[tac "omega" "omega", tac "decide" "decide +kernel" #["+kernel"]] == #[.pass]
#guard statuses { inp0 with lesson := "09-09" } #[] == #[.fail]
#guard statuses { inp0 with ranges := some #[(5, 9)] } #[tac "omega" "omega"] == #[.pass]
#guard (match Gap.scan "-- >>> GAP g1 (core): x\ntheorem t : True := by\n  trivial\n-- <<< GAP g1\n",
              Gap.scan "-- >>> GAP g1 (core): x\ntheorem t : True := by\n  sorry -- GAP\n-- <<< GAP g1\n" with
  | .ok l, .ok c => learnerRanges l c == #[(3, 3)]
  | _, _ => false)

end Grade
