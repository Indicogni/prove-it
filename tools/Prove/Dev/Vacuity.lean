-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
import Prove.Mutation
/-!
# Prove.Dev.Vacuity
`./prove dev vacuity <ID>… | --all`: the vacuity guard of AUTHORING §7.10 ("Kills items") and §16.2, an
authoring check on the protected solution of a statement- or definition-writing item. Each wrong
answer below replaces the body of a `learner_defs` or `learner_statements` definition in a copy of
the solution, and must be caught:

* **kills items** (`learner_defs` with `kills`): an always-true definition, an always-false one,
  and one that lists the reference objects (the data definitions the non-negated `kills` theorems
  name) must each make at least one locked or `kills` theorem false. The guard shows that by
  proving the theorem's negation (`¬ type_of% @T`) with a fixed battery (`decide`, `simp_all`,
  `simp`, `omega`) on the variant; a refutation the battery cannot find is written by the author
  as a theorem `refute_…` in `solutions/<item>/vacuity/<Variant>.lean` (`AlwaysTrue`,
  `AlwaysFalse`, `ListsObjects`), appended after the probes;
* **decidable statement items** (`mutation`): `True` must fail check 17 (every mutant survives),
  `False` must make the reference theorem false (refuted as above), a statement that mentions the
  implementation and one that inlines a copy of it must fail check 11.

A variant is graded with the real pipeline (`Prove.checkFile`) or elaborated with its refutation
probes; nothing is written into the course. Exit 0 when every variant is caught, 1 otherwise.
Owner: engine owner.
-/

namespace Prove
open Common System

/-- The GAP region that holds the body of `def <n>` (it encloses the `def` line, or is the first
region after it), and whether it encloses the header. -/
def defRegion? (scan : Gap.GapScan) (n : String) : Option (Gap.GapRegion × Nat) := do
  let short := (n.splitOn ".").getLastD n
  let declared := fun (i : Nat) =>
    match ((Mutation.tokens scan.lines[i]!).map (·.text)).toList.dropWhile (["protected", "noncomputable", "private", "@"].contains ·) with
    | "def" :: x :: _ | "abbrev" :: x :: _ => some x
    | _ => none
  -- the full name first, then the short name as written, then any `X.short`: `CachedStore.put` is
  -- never `Model.put` (open-25-gate §3 c)
  let tries : List (String → Bool) := [fun x => x == n || x.endsWith ("." ++ n), (· == short), (·.endsWith ("." ++ short))]
  let l ← tries.findSome? fun ok => (List.range scan.lines.size).find? fun i => (declared i).any ok
  let ln := l + 1
  match scan.regions.find? (fun r => r.openLine < ln && ln < r.closeLine) with
  | some r => some (r, ln)
  | none => (scan.regions.find? (·.openLine > ln)).map (·, ln)

/-- The solution with the body of `def <n>` replaced by `body` (one expression), and `extra`
lines put first in that region. A definition by pattern-matching equations (`| nil => …` lines
after a header without `:=`) gets ` :=` on the line before its first equation, and its equations
go (open-40-engine-requests §6). -/
def replaceDefBody (solution : String) (n body : String) (extra : Array String := #[]) : Option String := do
  let scan ← (Gap.scan solution).toOption
  let (r, ln) ← defRegion? scan n
  let inRegion := (List.range (r.closeLine - ln)).map (ln - 1 + ·)
  let assigns := fun (ls : Array String) (i : Nat) =>
    let t := Text.trimRight (Text.blankCommentsAndStrings ls[i]!)
    t.endsWith ":=" || t.endsWith ":= by"
  let firstEq := inRegion.find? fun i => (Text.trim scan.lines[i]!).startsWith "|"
  let lines := match firstEq with
    | some e => if r.openLine < ln && e ≥ ln && !((inRegion.filter (· < e)).any (assigns scan.lines)) then
        scan.lines.set! (e - 1) (scan.lines[e - 1]! ++ " :=") else scan.lines
    | none => scan.lines
  let headerEnd ← if r.openLine < ln then inRegion.find? (assigns lines)
    else some (r.openLine - 1)
  let keep := lines.extract 0 (headerEnd + 1)
  let pre := if r.openLine < ln then
      -- extra lines go after the open marker, before the header
      (lines.extract 0 r.openLine) ++ extra ++ (lines.extract r.openLine (headerEnd + 1))
    else keep ++ extra
  return Text.joinLines (pre ++ #[s!"  {body}"] ++ lines.extract (r.closeLine - 1) lines.size)

/-- The text a refutation run elaborates: the variant, every other region back to `sorry`, then
the probes and the author's refutations. -/
def refutationText (variant : String) (keepDef : String) (ns : String) (theorems defs : Array String)
    (author : Option String) : Option String := do
  let scan ← (Gap.scan variant).toOption
  let (keepR, _) ← defRegion? scan keepDef
  let mut out : Array String := #[]
  let mut next := 0
  for r in scan.regions do
    out := out ++ scan.lines.extract next r.openLine
    -- the other definitions keep the protected bodies (open-11-gate-requests §4b); proofs go back
    -- to `sorry`
    if r.id == keepR.id || r.kind == .statement then out := out ++ scan.body r
    else out := out ++ ((Gap.placeholderBody r (scan.body r)).toOption.getD #[])
    next := r.closeLine - 1
  out := out ++ scan.lines.extract next scan.lines.size
  let pre := if ns.isEmpty then "" else ns ++ "."
  let unfold := ", ".intercalate (defs.toList.map (pre ++ ·))
  let probes := theorems.mapIdx fun i t =>
    s!"theorem vacuity_refute_{i} : ¬ (type_of% @{pre}{t}) := by\n  first\n  | decide\n  | (intro h; simp_all [{unfold}]; done)\n  | (simp [{unfold}]; done)\n  | (intro h; simp [{unfold}] at h; done)\n  | (intro h; have h0 := h 0; simp [{unfold}] at h0; done)\n  | (intro h; have h1 := h 1; simp [{unfold}] at h1; done)\n  | omega"
  let frag := s!"namespace VacuityGuard\n\n" ++ "\n\n".intercalate probes.toList ++ "\n\nend VacuityGuard\n"
  return (gradedText (Text.joinLines out) (#[frag] ++ author.toArray)).1

/-- The type part of a `def` header (after the last top-level `:` before `:=`), for the result
sort. -/
def headerResult (solution n : String) : Option String := do
  let scan ← (Gap.scan solution).toOption
  let (_, ln) ← defRegion? scan n
  let l := scan.lines[ln - 1]!
  let beforeEq := (l.splitOn ":=").headD l
  let parts := beforeEq.splitOn " : "
  return Text.trim (parts.getLastD "")

/-- The explicit binder names of a `def` header (`(a b : T)`), in order. -/
def headerBinders (solution n : String) : Array String := Id.run do
  let some scan := (Gap.scan solution).toOption | return #[]
  let some (_, ln) := defRegion? scan n | return #[]
  let l := scan.lines[ln - 1]!
  let mut out := #[]
  for seg in (l.splitOn "(").drop 1 do
    let inner := (seg.splitOn ":").headD ""
    for w in (inner.splitOn " ").filter (· != "") do out := out.push w
  return out

/-- Every binder name of `def <n>`'s header line, explicit, implicit and instance (`cap` and `q`
for `def Full {cap : Nat} (q : BoundedQueue cap)`). -/
def headerParamNames (solution n : String) : Array String := Id.run do
  let some scan := (Gap.scan solution).toOption | return #[]
  let some (_, ln) := defRegion? scan n | return #[]
  let l := (scan.lines[ln - 1]!.splitOn ":=").headD ""
  let mut out := #[]
  for o in ["(", "{", "["] do
    for seg in (l.splitOn o).drop 1 do
      if (seg.splitOn ":").length < 2 then continue
      for w in (((seg.splitOn ":").headD "").splitOn " ").filter (· != "") do
        unless out.contains w do out := out.push w
  return out

/-- The type of the first explicit binder of `def <n>` (`Nat → Nat` for `(s : Nat → Nat)`). -/
def firstBinderType (solution n : String) : String := Id.run do
  let some scan := (Gap.scan solution).toOption | return ""
  let some (_, ln) := defRegion? scan n | return ""
  let inner := ((scan.lines[ln - 1]!.splitOn "(").getD 1 "").splitOn ")" |>.headD ""
  return Text.trim (":".intercalate ((inner.splitOn ":").drop 1))

/-- The type a `def x (a b : A) : R :=` line declares, as `A → A → R`. -/
def declaredType (l x : String) : String := Id.run do
  let header := (l.splitOn ":=").headD ""
  let mut rest := (Text.trim ((header.splitOn (x ++ " ")).drop 1 |> (x ++ " ").intercalate)).toList
  let mut tys : Array String := #[]
  while rest.headD ' ' == '(' do
    let inner := (rest.drop 1).takeWhile (· != ')')
    rest := ((rest.drop (inner.length + 2)).dropWhile (· == ' '))
    let s := String.ofList inner
    let names := ((s.splitOn ":").headD "").splitOn " " |>.filter (· != "")
    let t := Text.trim (":".intercalate ((s.splitOn ":").drop 1))
    tys := tys ++ names.toArray.map fun _ => t
  let r := Text.trim (String.ofList (rest.dropWhile (fun ch => ch == ':' || ch == ' ')))
  return " → ".intercalate (tys.push r).toList

#guard declaredType "def flat (_ : Nat) : Nat := 30" "flat" == "Nat → Nat"
#guard declaredType "def cappedAt (c _ : Nat) : Nat := c" "cappedAt" == "Nat → Nat → Nat"
#guard declaredType "def refSeq : Nat → Int := fun n => n" "refSeq" == "Nat → Int"

/-- The header of the declaration on 1-based line `i`, up to its `:=`: the statement may continue
on the following lines (CP2 review `hours_examples`). -/
def declHeader (lines : Array String) (i : Nat) : String := Id.run do
  let mut acc : Array String := #[]
  for j in [i - 1:lines.size] do
    let l := lines[j]!
    acc := acc.push ((l.splitOn ":=").headD "")
    if (l.splitOn ":=").length > 1 then break
  return " ".intercalate (acc.toList.map Text.trim)

#guard declHeader #["theorem t :", "    p 1 ∧ ¬ p 8 := by", "  sorry"] 1 == "theorem t : p 1 ∧ ¬ p 8"

/-- `ℕ`, `ℤ`, `ℚ`, `ℝ` written as `Nat`, `Int`, `Rat`, `Real`, so a type spelled in Mathlib's
notation compares equal to the same type spelled out. -/
def numberTypes (t : String) : String :=
  [("ℕ", "Nat"), ("ℤ", "Int"), ("ℚ", "Rat"), ("ℝ", "Real")].foldl (fun t (a, b) => t.replace a b) t

#guard numberTypes "ℕ → ℝ" == "Nat → Real"

/-- Data definitions the non-negated `kills` theorems of the solution name (the reference objects),
of the definition's argument type `ty` when it is given: a family (`cappedAt c`) or a value of
another type is not an object it can be applied to (open-CP1-engine-requests §2,
open-12-01-vacuity-and-answers §1). -/
def referenceObjects (solution ns : String) (kills : Array String) (ty : String := "") : Array String := Id.run do
  let lines := Text.splitLines solution
  -- `noncomputable def` and `protected def` objects too (open-35-gate-vacuity §1), and `ℕ` read
  -- as `Nat` (open-32-integrator-requests §10, open-33-gate-requests §2)
  let ty := numberTypes ty
  let defs := lines.filterMap fun l =>
    match ((Mutation.tokens l).map (·.text)).toList.dropWhile (["noncomputable", "protected", "private"].contains ·) with
    | "def" :: x :: rest =>
      if rest.contains "Prop" || (!ty.isEmpty && numberTypes (declaredType l x) != ty) then none else some x
    | _ => none
  let mut out := #[]
  for k in kills do
    let some i := Prove.Either.declLine? lines k | continue
    let header := declHeader lines i
    -- the statement: after the first `:` outside the binders' parentheses
    let cs := header.toList
    let mut depth : Int := 0
    let mut at_ : Option Nat := none
    for h : j in [0:cs.length] do
      let ch := cs[j]
      if ch == '(' || ch == '{' || ch == '[' then depth := depth + 1
      else if ch == ')' || ch == '}' || ch == ']' then depth := depth - 1
      else if ch == ':' && depth == 0 && at_.isNone then at_ := some j
    let some j := at_ | continue
    let binders := String.ofList (cs.take j)
    let stmt := Text.trim (String.ofList (cs.drop (j + 1)))
    -- a kill `∀ c, ¬ …` is negated too
    let body := Text.trim ((stmt.splitOn ", ").drop 1 |> ", ".intercalate)
    if stmt.startsWith "¬" || (stmt.startsWith "∀" && body.startsWith "¬") then continue
    -- a numeral is an object only in a closed statement (`Overdrawn 5 3`), never in arithmetic
    -- under a quantifier (`∀ b k, Overdrawn b (b + k + 1)`, whatever brackets come first)
    let closed := !(binders.contains '(') && !(stmt.contains '∀') && !(stmt.contains '∃')
    let numeric := ty.isEmpty || ["Nat", "Int"].contains ty
    for t in Mutation.tokens stmt do
      if (t.kind == .ident && defs.contains t.text) || (closed && numeric && t.kind == .num) then
        unless out.contains t.text do out := out.push t.text
  let _ := ns
  return out

/-- What one refutation run found: a refuted theorem's type, and the first error inside the
variant's own declaration (the variant does not elaborate: `default` at a type with no
`Inhabited` instance, an object listing at a dependent type). -/
structure Refutation where
  refuted : Option String := none
  variantError : Option String := none
  /-- The refutation is the author's `refute_*` (it may refute a hidden check's statement). -/
  byAuthor : Bool := false

/-- Run one refutation: does some `vacuity_refute_*` (or the author's `refute_*`) elaborate? With
`decl`, also report an error inside that declaration. -/
def runRefutationIn (c : Ctx) (pkg : Package) (label text : String) (decl : String := "") : IO Refutation := do
  let ws ← Workspace.create c label
  try
    let file := ws.dir / "Vacuity.lean"
    IO.FS.writeFile file text
    let out := ws.dir / "vacuity.worker.json"
    let a : WorkerArgs := { file := file.toString, out := out.toString, moduleName := some "Vacuity",
                            heartbeats := heartbeatCap, root := some c.layout.root.toString, states := false }
    let _ ← runWorker c pkg a.toArgs maxTimeout
    let .ok w ← WorkerOutput.load out | return {}
    let errsIn := fun (d : WDecl) => match d.range with
      | some rg => w.messages.any fun (m : WMessage) => m.severity == "error" && rg.line ≤ m.range.line && m.range.line ≤ rg.endLine
      | none => true
    let ok := w.decls.filter fun d => d.kind == "theorem" && !d.usesSorry && !errsIn d &&
      ((d.name.splitOn "vacuity_refute_").length > 1 || ((d.name.splitOn ".").getLastD "").startsWith "refute_")
    let ownErr := if decl.isEmpty then none else
      (w.decls.find? fun d => nameMatches decl d.name && d.kind != "theorem").bind fun d =>
        match d.range with
        | some rg => (w.messages.find? fun (m : WMessage) => m.severity == "error" && rg.line ≤ m.range.line && m.range.line ≤ rg.endLine).map
            fun m => (m.text.splitOn "\n").headD ""
        | none => none
    return { refuted := ok[0]?.map (·.type), variantError := ownErr,
             byAuthor := ok[0]?.any fun d => (d.name.splitOn "vacuity_refute_").length == 1 }
  finally
    if (← IO.getEnv "PROVE_KEEP").isNone then ws.remove

def runRefutation (c : Ctx) (pkg : Package) (label text : String) : IO (Option String) :=
  return (← runRefutationIn c pkg label text).refuted

/-- The variant with every other region's proof replaced by a bare `sorry` (no marker): the
item is then out of its starter state and has no error, so checks 11 and 17 report on the
variant's statement alone. -/
def othersToSorry (variant keepDef : String) : String := Id.run do
  let some scan := (Gap.scan variant).toOption | return variant
  let some (keepR, _) := defRegion? scan keepDef | return variant
  let mut out : Array String := #[]
  let mut next := 0
  for r in scan.regions do
    out := out ++ scan.lines.extract next r.openLine
    -- the helpers go too: a helper about another learner definition fails once that definition is
    -- `sorry`, and its error hid every finding of the variant (open-25-gate §3 b,
    -- open-capstone-stack-vm-requests §3)
    if r.id == keepR.id then out := out ++ scan.body r
    else
      let ph := (Gap.placeholderBody r (scan.body r)).toOption.getD #[]
      out := out ++ ph.map fun l => if Gap.isPlaceholder l then (l.replace " -- GAP" "") else l
    next := r.closeLine - 1
  out := out ++ scan.lines.extract next scan.lines.size
  return Text.joinLines out

/-- Grade a variant through the real pipeline; return its failing findings. -/
def gradeVariantFindings (c : Ctx) (k : Course) (f : ItemFiles) (cfg : CheckConfig) (kinds : LeanKinds)
    (lesson : Option String) (fileName text : String) : IO (Array Finding) := do
  let dir := c.layout.outDir / "vacuity" / s!"{f.id}-{← IO.monoNanosNow}"
  IO.FS.createDirAll dir
  try
    IO.FS.writeFile (dir / fileName) text
    let r ← checkFile c k f cfg {} kinds lesson (dir / fileName)
    return r.findings.filter (·.status == .fail)
  finally
    try IO.FS.removeDirAll dir catch _ => pure ()

/-- Grade a variant through the real pipeline; return its failing checks' slugs. -/
def gradeVariant (c : Ctx) (k : Course) (f : ItemFiles) (cfg : CheckConfig) (kinds : LeanKinds)
    (lesson : Option String) (fileName text : String) : IO (Array String) :=
  return (← gradeVariantFindings c k f cfg kinds lesson fileName text).map (·.check.slug)

/-- `./prove dev vacuity <ID>…`. -/
def cmdDevVacuity (c : Ctx) (args : List String) : IO UInt32 := do
  let all := args.contains "--all"
  let args := args.filter (!·.startsWith "--")
  if args.isEmpty && !all then throw <| IO.userError "usage: ./prove dev vacuity <ID>… | --all"
  -- `--all` (CI): every item whose check.toml names `learner_defs` or `learner_statements`
  let args ← if !all then pure args else do
    let mut ids := #[]
    for (id, _) in ← allItems c do
      let some iid := ItemId.parse? id | continue
      let .ok f ← resolveItem c.layout iid | continue
      let cfg ← loadHeader f.checkToml
      unless (cfg.learnerDefs ++ cfg.learnerStatements).isEmpty do ids := ids.push id
    if ids.isEmpty then IO.println "dev vacuity: no statement- or definition-writing items"
    pure ids.toList
  let k ← loadCourse c
  let kinds ← loadKinds c
  let mut ok := true
  for a in args do
    let some id := ItemId.parse? a | throw <| IO.userError s!"usage: `{a}` is not an item ID"
    let f ← match ← resolveItem c.layout id with
      | .ok f => pure f
      | .error e => throw <| IO.userError e
    let cfg ← loadHeader f.checkToml
    let lesson := itemLesson k f.id
    let files := (← listDir f.solutionDir).filter fun n => n.endsWith ".lean" && cfg.hidden != some n
    let targets := cfg.learnerDefs ++ cfg.learnerStatements
    if targets.isEmpty then
      IO.println s!"{f.id}: no `learner_defs` or `learner_statements`; nothing to guard"; continue
    for fileName in files do
      let solution ← IO.FS.readFile (f.solutionDir / fileName)
      let ns := Mutation.fileNamespace solution
      for d in targets do
        if (Gap.scan solution).toOption.bind (defRegion? · d) |>.isNone then continue
        let result := (headerResult solution d).getD ""
        let isProp := result.endsWith "Prop"
        let line := fun (variant : String) (caught : Bool) (how : String) =>
          s!"{f.id}  {d}  {variant}: {if caught then "caught" else "NOT CAUGHT"} ({how})"
        let report := fun (variant : String) (caught : Bool) (how : String) => do
          IO.println (line variant caught how)
          return caught
        -- `none`: the variant does not apply to this definition (it does not elaborate, or no object
        -- can be listed); reported, never counted against the item (open-21-03-vacuity-fin-result,
        -- open-21-gate-requests §1 and §2, open-26-gate-requests §1)
        let report3 := fun (variant : String) (r : Option Bool) (how : String) => do
          match r with
          | none => IO.println s!"{f.id}  {d}  {variant}: not applicable ({how})"; return true
          | some b => report variant b how
        let authorFor := fun (v : String) => do
          let p := f.solutionDir / "vacuity" / s!"{v}.lean"
          if ← p.pathExists then pure (some (← IO.FS.readFile p)) else pure none
        -- only the theorems whose statement names the definition (never an unchosen `either` slot
        -- that is false for another reason: open-CP1-engine-requests §2)
        let lines := Text.splitLines solution
        let short := (d.splitOn ".").getLastD d
        let theorems := (cfg.locked ++ cfg.kills).filter fun t =>
          match Prove.Either.declLine? lines t with
          | some i => ((Mutation.tokens (declHeader lines i)).any (·.text == short))
          | none => true
        let refute := fun (v body : String) => do
          let some variant := replaceDefBody solution d body | return ((some false : Option Bool), "the variant could not be written")
          let some text := refutationText variant d ns theorems targets (← authorFor v)
            | return (some false, "the refutation file could not be written")
          let r ← runRefutationIn c f.pkg s!"{f.id}-vacuity" text d
          match r.refuted, r.variantError with
          -- a refutation of a hidden check's statement is a requirement, not a locked theorem
          -- (open-46-requests §12.2)
          | some t, _ => return (some true, s!"{if r.byAuthor then "a requirement" else "a locked theorem"} is false for it: `{t}`")
          | none, some e => return (none, s!"the variant does not elaborate, so no answer can take this form: {e}")
          | none, none => return (some false, s!"no locked theorem was refuted; prove one false in solutions/…/vacuity/{v}.lean as `theorem refute_… : ¬ …`")
        -- a refuted locked theorem, else a hidden evaluation that fails for the variant
        let caughtOrHidden := fun (v body : String) => do
          let some variant := replaceDefBody solution d body | return ((some false : Option Bool), "the variant could not be written")
          let fs ← gradeVariantFindings c k f cfg kinds lesson fileName (othersToSorry variant d)
          -- any hidden check that fails for the variant (a `rfl` theorem too, not only an
          -- evaluation), unless it only met the `sorry` of the other definitions
          -- (open-40-engine-requests, gate builder's note; open-46-requests §12.2)
          if let some h := fs.find? fun x => x.check == .hiddenChecks &&
              ((x.message.splitOn "is false for your answer").length > 1 || (x.message.splitOn "Lean computed a different value").length > 1 ||
               (x.message.startsWith "a hidden check failed" && (x.message.splitOn "sorry").length == 1)) then
            return (some true, s!"a hidden check fails for it: {(h.message.splitOn ": ").drop 1 |> ": ".intercalate}")
          refute v body
        unless isProp do
          -- a data definition (open-11-01 §2, open-11-gate §4a, CP2 §4.3): a constant and, where
          -- the types allow it, the identity must each make a locked theorem false
          let arg := (headerBinders solution d)[0]?.getD ""
          -- caught by a hidden evaluation (`#guard`, `example … := rfl`), or a locked theorem refuted
          let (r, how) ← caughtOrHidden "Constant" "default"
          ok := (← report3 "a constant (`default`)" r how) && ok
          if !arg.isEmpty then
            let (r, how) ← caughtOrHidden "Identity" arg
            -- the identity only fits when the argument has the result's type: an ill-typed variant
            -- says nothing, so it is reported, never counted against the item
            if r.isNone then IO.println s!"{f.id}  {d}  the identity: not applicable ({how})"
            else IO.println (line "the identity" (r == some true) (if r == some true then how else s!"not shown ({how}); it fits only when `{arg}` has type `{result}`"))
          continue
        let binders := headerBinders solution d
        let lam := fun (e : String) => if binders.isEmpty then s!"by intros; exact {e}" else e
        -- check 17 judges the mutation item's statement only; another `Prop` definition of the item (a
        -- representation invariant on the hypothesis side) takes the kills-style probes below
        -- (open-25-gate §3 a)
        let isSpec := cfg.mutation.any fun m => nameMatches m.spec d || nameMatches d m.spec
        if isSpec then
          let m := cfg.mutation.get!
          -- True: every mutant survives
          let slugs ← match replaceDefBody solution d (lam "True") with
            | some v => gradeVariant c k f cfg kinds lesson fileName (othersToSorry v d)
            | none => pure #[]
          ok := (← report "always true" (slugs.contains "mutation") "check 17 must fail") && ok
          let (r, how) ← refute "AlwaysFalse" (lam "False")
          ok := (← report3 "always false" r how) && ok
          let fn := binders[0]?.getD "f"
          let mention := if binders.isEmpty then s!"fun {fn} => {fn} = {m.impl}" else s!"{fn} = {m.impl}"
          let slugs ← match replaceDefBody solution d mention with
            | some v => gradeVariant c k f cfg kinds lesson fileName (othersToSorry v d)
            | none => pure #[]
          ok := (← report "mentions the implementation" (slugs.contains "vocabulary") "check 11 must fail") && ok
          let lines := Text.splitLines solution
          let copy := match Mutation.implBlock? lines m.impl with
            | some (a, b) => Mutation.rename ("\n".intercalate (lines.extract a (b + 1)).toList) m.impl "vacuityCopy"
            | none => ""
          let inline := if binders.isEmpty then s!"fun {fn} => {fn} = vacuityCopy" else s!"{fn} = vacuityCopy"
          let variant := (replaceDefBody solution d inline (Text.splitLines copy)).map (othersToSorry · d)
          let slugs ← match variant with
            | some v => gradeVariant c k f cfg kinds lesson fileName v
            | none => pure #[]
          -- only check 11 catches a copy, never a policy failure (owner ruling 0006 #14); a copy
          -- that uses only the logical core, or no constant beyond those the reference statement
          -- uses (the 2026-12-09 addendum to 0000), no vocabulary that admits the reference can
          -- refuse: compare the constants check 11 refuses for each with an empty vocabulary
          let refused := fun (text : String) => do
            let fs ← gradeVariantFindings c k f { cfg with vocabulary := #[], vocabularyByName := #[] } kinds lesson fileName text
            return (fs.filter (·.check == .vocabulary)).filterMap fun x => ((x.message.splitOn " uses `")[1]?).bind (·.splitOn "`" |>.head?)
          let beyond : Option (Array String) ← if slugs.contains "vocabulary" then pure none else match variant with
            | some v => do
              let cs ← refused v
              let rs ← if cs.isEmpty then pure #[] else refused (othersToSorry solution d)
              pure (if cs.all rs.contains then some cs else none)
            | none => pure none
          if beyond == some #[] then
            IO.println (s!"{f.id}  {d}  inlines a copy of the implementation: not applicable (" ++ "the implementation uses only the logical core of check 11, so no vocabulary can refuse a copy; the item README must say that a statement which recomputes the function passes and inherits its bugs, AUTHORING §7.10)")
          else if let some cs := beyond then
            IO.println s!"{f.id}  {d}  inlines a copy of the implementation: not applicable (the implementation uses no constant beyond those the reference statement uses ({", ".intercalate (cs.toList.map (s!"`{·}`"))}), so no vocabulary that admits the reference statement can refuse a copy; the item README must say that a statement which recomputes the function passes and inherits its bugs, owner ruling 0000, addendum 2026-12-09)"
          else
            ok := (← report "inlines a copy of the implementation" (slugs.contains "vocabulary") "check 11 must fail") && ok
        else
          let probe := if cfg.mutation.isSome then caughtOrHidden else refute
          let (r, how) ← probe "AlwaysTrue" (lam "True")
          ok := (← report3 "always true" r how) && ok
          let (r, how) ← probe "AlwaysFalse" (lam "False")
          ok := (← report3 "always false" r how) && ok
          let argTy := firstBinderType solution d
          let objs := referenceObjects solution ns cfg.kills argTy
          -- an argument type that mentions the definition's own parameters (`BoundedQueue cap`): no
          -- object of one fixed type fits every `cap` (open-21-gate-requests §1)
          let x0 := binders[0]?.getD ""
          let dependsOn := (Mutation.tokens argTy).filter fun t => t.kind == .ident && t.text != x0 &&
            (headerParamNames solution d).contains t.text
          -- an object declared after the definition cannot be named in its body (open-CP1-engine-requests §8)
          let defLine := fun (o : String) => lines.findIdx? fun l =>
            match ((Mutation.tokens l).map (·.text)).toList with
            | "def" :: x :: _ => x == o
            | _ => false
          let dLine := ((Gap.scan solution).toOption.bind (defRegion? · d)).map (·.2) |>.getD 0
          let later := objs.filter fun o => match defLine o with | some i => decide (i + 1 > dLine) | none => false
          if let some t := dependsOn[0]? then
            IO.println s!"{f.id}  {d}  lists the reference objects: not applicable (the argument type `{argTy}` depends on `{t.text}`, so no object of one type fits every `{t.text}`)"
          else if objs.isEmpty then
            IO.println s!"{f.id}  {d}  lists the reference objects: not applicable (no non-negated `kills` statement names an object of type `{argTy}`)"
          else if !later.isEmpty then
            IO.println s!"{f.id}  {d}  lists the reference objects: not applicable (the objects are defined after `{short}`, so its body cannot name them: {", ".intercalate later.toList})"
          else
            let x := binders[0]?.getD "a"
            let disj := " ∨ ".intercalate (objs.toList.map (s!"{x} = {·}"))
            let body := if binders.isEmpty then s!"fun {x} => {disj}" else disj
            let (r, how) ← probe "ListsObjects" body
            ok := (← report3 "lists the reference objects" r how) && ok
          -- the item's own regression list (open-12-requests §13): `vacuity/extra/<Name>.lean`
          -- holds a body (the lines before its first `theorem`) and optional `refute_…` theorems
          for n in (← listDir (f.solutionDir / "vacuity" / "extra")).filter (·.endsWith ".lean") do
            let ls := Text.splitLines (← IO.FS.readFile (f.solutionDir / "vacuity" / "extra" / n))
            let i := (ls.findIdx? fun l => (Text.trim l).startsWith "theorem ").getD ls.size
            let body := " ".intercalate ((ls.extract 0 i).toList.map Text.trim |>.filter fun l => !l.isEmpty && !l.startsWith "--")
            let some variant := replaceDefBody solution d body | continue
            let author := "\n".intercalate (ls.extract i ls.size).toList
            let some text := refutationText variant d ns theorems targets (some author) | continue
            let r ← runRefutation c f.pkg s!"{f.id}-vacuity" text
            -- `-- survivor: <why>` marks a wrong definition the item documents as passing
            let survivor := ls.findSome? fun l => Text.dropPrefix? (Text.trim l) "-- survivor:"
            let caught ← report s!"extra {(n.dropSuffix ".lean").toString}" r.isSome
              ((r.map (s!"a locked theorem is false for it: `{·}`")).getD
                ((survivor.map (s!"a documented survivor:{·}")).getD "no locked theorem was refuted"))
            ok := (caught || survivor.isSome) && ok
  return if ok then exitPass else exitFail

end Prove
