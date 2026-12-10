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
  kinds are always allowed; an unknown kind fails "not a tactic this course teaches"; an unlisted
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
  /-- Declarations of the course modules compiled for this run (a `libs` variant, the item's own
  modules in `meta = "module"`): supplied, so not library constants. -/
  localNames : Array String := #[]
  /-- The live constants of each learner declaration, from the clean process (`GradeReport.uses`);
  empty when it did not run, and then `names_used` reads the written words. -/
  uses : Array UseRow := #[]
  /-- Each path's title (`mastery-math`, `Mastery (mathematics)`), for refusals that name paths. -/
  titles : Array (String × String) := #[]
  /-- The learner's chosen path (`./prove path`), or empty: a refusal says whether it is theirs. -/
  ownPath : String := ""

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
  [("Lean.Parser.Term.have", "have"), ("Lean.Parser.Term.suffices", "suffices"),
   -- `match h : e with` names its equation as `cases h : e` does, and comes with it
   -- (open-06-cases-with-equation)
   (matchDiscrEqnKind, "cases-eq")]

/-- How a refusal names a term form of `termFormTactic`: its keyword, or for the equation of a
`match`, the form as written. -/
def termFormShown (kind tid : String) : String :=
  if kind == matchDiscrEqnKind then "`h :` in `match h : e`" else s!"`{tid}`"

/-- The binder parts of a notation that holds them: the `x ∈ s` of `∑ x ∈ s, f x` and `∏`
(`bigOpBinder`), the `n` of `∀ᶠ n in l, p n` and the `x` of `{x | p x}` (`extBinder`). Each is
part of the notation around it, which check 12 judges by its own kind, so a row for the notation
covers it as written (open-34-02-requests §1, open-34-gate-requests §1, open-35-construct-rows,
open-32-integrator-requests §2). Outside such a notation the node is judged as any other. -/
def binderSubKinds : List String :=
  ["BigOperators.bigOpBinder", "BigOperators.bigOpBinders", "BigOperators.bigOpBinderParenthesized",
   "BigOperators.bigOpBinderCollection", "Batteries.ExtendedBinder.extBinder",
   "Batteries.ExtendedBinder.extBinders", "Batteries.ExtendedBinder.extBinderParenthesized",
   "Batteries.ExtendedBinder.extBinderCollection"]

/-- The metaprogramming commands and quotations of chapters 43 and 44 (and `s!`, `m!`), each
judged by its own kind (registry entries `cmd-*`, `quot-*`). -/
def metaHolderKinds : List String :=
  ["macro", "macro_rules", "syntax", "syntaxCat", "notation", "mixfix", "elab", "elab_rules",
   "initialize", "quot"].map ("Lean.Parser.Command." ++ ·) ++
  ["Lean.Parser.Term.quot", "Lean.Parser.Tactic.quot", "termS!_", "Lean.termM!_",
   -- the name literal of `` `n `` is part of it (open-44-03-requests §1)
   "Lean.Parser.Term.quotedName", "Lean.Parser.Term.doubleQuotedName",
   -- `#lint only docBlame in Ns` (46-02): its `in Ns` is part of it
   "Batteries.Tactic.Lint.«command#lint+-*Only___»"]

/-- The parts of a metaprogramming command's signature (arguments, atoms, categories,
precedences, the `infixl` of `infixl:65 …`), the antiquotations `$x` of a quotation and the pieces
of an interpolated string: inside a `metaHolderKinds` node they are judged with it, as
`binderSubKinds` are with their notation. -/
def metaSubKind (k : String) : Bool :=
  k.startsWith "Lean.Parser.Syntax." || (k.splitOn "antiquot").length > 1 ||
  -- the combinators of a signature (`rule,*`, `x*`, `x?`, `sepBy(…)`), and a name literal's atom
  -- (open-43-engine-requests §2, open-44-03-requests §1)
  k.startsWith "«stx" || k.startsWith "stx_" || k == "name" || k == "Batteries.Tactic.Lint.inProject" ||
  ["macroArg", "macroTail", "macroRhs", "elabTail", "elabArg", "initializeKeyword", "identPrec",
   "infix", "infixl", "infixr", "prefix", "postfix", "namedPrio", "namedName", "optNamedName",
   "optKind"].any (fun x => k == "Lean.Parser.Command." ++ x) ||
  ["Lean.Parser.precedence", "precMax", "interpolatedStrKind", "interpolatedStrLitKind"].contains k

/-- The registry entries of the commands that declare syntax: a node whose kind the graded file
declares is available where one of them is (43-02 on). -/
def fileSyntaxCommands : List String := ["cmd-notation", "cmd-infix", "cmd-syntax", "cmd-macro", "cmd-elab"]

/-- Does range `a` lie inside range `b`? -/
def rangeWithin (a b : Range) : Bool :=
  let le := fun (a b c d : Nat) => a < c || (a == c && b ≤ d)
  le b.line b.col a.line a.col && le a.endLine a.endCol b.endLine b.endCol

/-- Tactics whose arguments name a head symbol to work on, not a fact the proof uses: `push Not`
moves the constant `Not`, which no row introduces as a lemma (open-30-requests §1,
open-32-integrator-requests §3). Constants inside them are not library uses. -/
def headArgumentTactics : List String := ["Mathlib.Tactic.Push.pushStx"]

/-- Node kinds that make up an attribute list (`@[simp]`); they are judged by attribute name. -/
def isAttributeKind (k : String) : Bool :=
  k == "Lean.Parser.Term.attributes" || k == "Lean.Parser.Term.attrInstance" ||
    k == "Lean.Parser.Term.attrKind" || k.startsWith "Lean.Parser.Attr."

/-- The lines the learner writes: each GAP region's body in the learner file, minus the lines
equal to a header line the challenge keeps for that region (`Gap.reconstructChallenge`), wherever
the learner's own lines moved them (open-04-policy-shifted-lines). -/
def learnerRanges (learner challenge : Gap.GapScan) : Array (Nat × Nat) :=
  learner.regions.flatMap fun r =>
    let kept := match challenge.regions.find? (·.id == r.id) with
      | some cr => (challenge.body cr).filter (!Gap.isPlaceholder ·)
      | none => #[]
    let body := learner.body r
    if kept.isEmpty then #[(r.openLine + 1, r.closeLine - 1)] else
    ((List.range body.size).filter (fun i => !kept.contains body[i]!)).toArray.map fun i =>
      (r.openLine + 1 + i, r.openLine + 1 + i)

/-- The source at a range, on one line, at most 40 characters (`none` without source). -/
def quoteAt (src : Array String) (r : Range) : Option String := do
  let line ← src[r.line - 1]?
  let t := Text.trim ((line.drop r.col).toString)
  let t := if r.endLine == r.line && r.endCol > r.col then Text.trim ((t.take (r.endCol - r.col)).toString) else t
  guard !t.isEmpty
  return if t.length > 40 then (t.take 40).toString ++ "…" else t

/-- `lesson 05-02`, or a set's step as it is (`CP1`, `capstone-essentials`, `drills`). -/
def pointName (l : String) : String :=
  if (l.take 2).all Char.isDigit then s!"lesson {l}" else l

/-- The lessons that introduce an entry, for "introduced in …". -/
def introLessons (is : Array Intro) : String :=
  -- in course order, whatever the order of the rows (`41-03, 32-04` read as a typo)
  ", ".intercalate (((is.filter (·.readingOnly != some true)).map (·.lesson)).toList.eraseDups.mergeSort (· ≤ ·))

/-- A path's title for a refusal (`Mastery (mathematics)`), else its name. -/
def PolicyInput.title (inp : PolicyInput) (n : String) : String :=
  ((inp.titles.find? (·.1 == n)).map (·.2)).getD n

/-- `a`, `a and b`, `a, b and c`. -/
def andList (xs : List String) : String :=
  match xs.reverse with
  | [] => ""
  | [x] => x
  | x :: rest => s!"{", ".intercalate rest.reverse} and {x}"

#guard andList ["a", "b", "c"] == "a, b and c" && andList ["a"] == "a"

/-- Why something introduced by `is` cannot be used at the item's lesson: introduced later, or
introduced earlier on some paths but skipped by others (red-team round 2: "`let` is not
available yet at 05-06: it is introduced in 02-06" read as a contradiction; the Essentials path
skips 02-06). Where the paths through the lesson differ, the refusal names which lesson
introduces it on which path and which path does not take it, and says when that path is the
learner's (mastery-software review: "`Quotient.sound` is not available yet at lesson 41-05; it is
introduced later" on the path whose 41-00 teaches it; this replaces the earlier rule of naming no
path, open-24-engine-messages §1). An introduction that is reading only everywhere is said to be
one, never "introduced in ," with an empty lesson (open-46-empty-lesson-name). -/
def notYet (inp : PolicyInput) (is : Array Intro) : String :=
  let through := pathsThrough inp.paths inp.lesson
  let missing := through.filter (!availableOn · is inp.lesson)
  let names := (missing.map (·.name)).toList.eraseDups
  let writable := is.filter (·.readingOnly != some true)
  -- skipped: none of those paths holds an introducing lesson at all (the Essentials path and
  -- 02-06); otherwise it comes later on some path
  -- (the Mastery closure puts 02-06 after chapter 36 on `mastery-math` through math-express, so
  -- "skipped" is read in course order: every introduction comes before the item's lesson)
  let skipped := (missing.all fun p => !writable.any fun i => (i.path == "*" || i.path == p.name) && p.lessons.contains i.lesson) ||
    (((inp.lesson.take 2).toString.toNat?).isSome && writable.all fun i => i.lesson < inp.lesson)
  -- the lesson being graded is never named as an introducing lesson here: it introduces the
  -- thing on another path only, which reads as a contradiction (open-33-01-split-mastery §4)
  let others := writable.filter (·.lesson != inp.lesson)
  -- each path through the lesson that takes it in time: its first introducing lesson there; the
  -- lessons are named per path when two groups of paths differ (41-00 on Mastery (software), 32-05
  -- on Mastery (mathematics)), and plainly otherwise, so a long list never names every path
  let pnames := (through.map (·.name)).toList.eraseDups
  let lessonsOn := fun (n : String) => ((others.filter fun i => (i.path == "*" || i.path == n) &&
      through.any fun p => p.name == n && p.lessons.contains i.lesson).map (·.lesson)).toList.eraseDups
  let firstOn := fun (n : String) => (lessonsOn n).foldl (fun (m : Option String) l => match m with
    | some x => if l < x then some l else some x
    | none => some l) none
  let groups := (pnames.filter (!names.contains ·)).foldl (fun (acc : List (String × List String)) n =>
    match firstOn n with
    | none => acc
    | some l => if acc.any (·.1 == l) then acc.map fun (l', ns) => if l' == l then (l', ns ++ [n]) else (l', ns)
      else acc ++ [(l, [n])]) []
  let where_ := if skipped && groups.length == 2 then
      andList (groups.map fun (l, ns) => s!"{l} on {andList (ns.map inp.title)}")
    else introLessons others
  let who := fun (n : String) => if n == inp.ownPath then s!"your path, {inp.title n}," else inp.title n
  -- a path that lacks it on some of its routes only (mastery-math through math-express)
  let lacks := names.map fun n =>
    if through.all (fun p => p.name != n || !availableOn p is inp.lesson) then who n else s!"one route of {who n}"
  let verb := if lacks.length == 1 then "does" else "do"
  let mine := if inp.ownPath.isEmpty || names.contains inp.ownPath || !pnames.contains inp.ownPath then "" else
    match lessonsOn inp.ownPath with
    | [] => ""
    | ls => s!" (your path, {inp.title inp.ownPath}, takes it in {", ".intercalate ls}, but an exercise accepts only what every path through its lesson has introduced)"
  if writable.isEmpty then
    match (is.map (·.lesson)).toList.eraseDups with
    | [] => s!"is not introduced on any path through {pointName inp.lesson}, so it cannot be used here"
    | ls => s!"is shown in {", ".intercalate ls} for reading only: no exercise asks you to write it, so it cannot be used here"
  else if others.isEmpty then
    s!"is introduced in this lesson on some paths only, not on every path through {pointName inp.lesson}, so it cannot be used here"
  else if skipped && !names.isEmpty then
    s!"is introduced in {where_}, a lesson that not every path through {pointName inp.lesson} takes, so it cannot be used here: {andList lacks} {verb} not take it{mine}"
  else s!"is not available yet at {pointName inp.lesson}: it is introduced in {where_}{mine}"

/-- A syntax kind as a reader sees it: `«term_≤_»` is `≤`, `Lean.Parser.Term.doMatch` is
`doMatch` (open-01-engine-messages §1). -/
def prettyKind (k : String) : String :=
  match Text.dropPrefix? k "«term" with
  | some r => String.ofList (((r.dropSuffix "»").toString.toList.dropWhile (· == '_')).reverse.dropWhile (· == '_')).reverse
  | none => (k.splitOn ".").getLastD k

#guard prettyKind "«term_≤_»" == "≤" && prettyKind "«term-_»" == "-" && prettyKind "Lean.Parser.Term.doMatch" == "doMatch"

/-- What to write instead of a construct the item's lesson cannot use, when an earlier construct
does the same job. -/
def termAlternative : String → Option String
  | "let-term" => some "a term `have h : T := v; e` (introduced in 04-04) does the same job here"
  | _ => none

/-- A way forward for a library name the course has not introduced, keyed by the name as written
or as Lean resolved it (Phase 5 walks: `Iff.trans`, `List.mem_append`, `if_pos`, `HEq.rfl`). -/
def nameRoute (n : String) : Option String :=
  let short := (n.splitOn ".").getLastD n
  if n == "Iff.trans" then some "rewrite with both equivalences instead: `rw [h1, h2]`"
  else if ["mem_append", "mem_singleton", "mem_cons", "mem_nil_iff", "mem_cons_self"].contains short && n.startsWith "List." then
    some "`simp` proves list-membership facts of this shape"
  else if ["if_pos", "if_neg", "ite_true", "ite_false", "if_true", "if_false"].contains short then
    some "`simp [h]` (with `h` the condition) or `split` takes the `if` apart"
  else if n == "HEq.rfl" then some "write `HEq.refl _`"
  else none

#guard nameRoute "List.mem_append" == some "`simp` proves list-membership facts of this shape" && nameRoute "foo" == none

/-- A way forward for a construct a lesson cannot use, by syntax kind (Phase 5 walks). -/
def constructRoute : String → Option String
  | "Lean.Parser.Term.termReturn" => some "outside a `do` block, write `pure x` instead of `return x`"
  | "interpolatedStrKind" => some "for an error message with values in it, write `throwError m!\"…\"` (44-02)"
  | _ => none

/-- `X` from Lean's deprecation warning "`A` has been deprecated: use `X` instead". -/
def deprecatedFor? (text : String) : Option String := do
  guard ((text.splitOn "deprecated").length > 1)
  let r ← (text.splitOn "use `")[1]? <|> (text.splitOn "Use `")[1]?
  let x := (r.splitOn "`").headD ""
  guard !x.isEmpty
  return x

#guard deprecatedFor? "`Set.mem_diff` has been deprecated: use `Set.mem_sdiff` instead" == some "Set.mem_sdiff" &&
  deprecatedFor? "`Nat.le_step` has been deprecated: Use `Nat.le_succ_of_le` instead" == some "Nat.le_succ_of_le"

/-- What to write instead of a tactic the item's lesson cannot use, when tactics available there do
the same job: the ids those tactics need, and the advice (open-12-split-simpa-paths: `split` and
`simpa` are refused from 11-03 on because math-express skips 09 and 10-05). -/
def tacticAlternative : String → Option (Array String × String)
  | "split" => some (#["by_cases", "simp"],
      "split the `if` yourself with `by_cases h : c` (`c` its condition), then close each case with `simp [f, h]` (`f` the function that holds the `if`)")
  | "simpa" => some (#["simp", "exact"],
      "simplify first with `simp [...] at h ⊢`, then close the goal with `exact h`")
  | _ => none

/-- Search tactics, which print a suggestion and are never part of a finished proof: left in a
graded file they are refused whatever `search` says (open-33-requests §7, open-34-checker-requests §2:
an item passed with `exact?` still in the file). -/
def searchTactics : List (String × String) :=
  [("Lean.Parser.Tactic.exact?", "exact?"), ("Lean.Parser.Tactic.apply?", "apply?"),
   ("Lean.Parser.Tactic.rewrites?", "rw?"), ("Lean.Parser.Tactic.simpTrace", "simp?"),
   ("Mathlib.Tactic.Hint.hintStx", "hint")]

/-- A tactic's text as a refusal quotes it: its first line, at most 40 characters. -/
def excerpt (t : String) : String :=
  let l := ((t.splitOn "\n").headD t)
  if l.length > 40 then (l.take 40).toString ++ "…" else l

#guard excerpt "simp only [a, b]" == "simp only [a, b]" && (excerpt (String.ofList (List.replicate 50 'x'))).length == 41

/-- The registry kind of a tactic the file declares itself (`macro-defined`). -/
def fileSyntaxKind : String := "@file-syntax"

/-- Why one tactic node is refused, or `none`. A denied tactic (`tactics_deny`, or
`tactics_deny_by_name` for its theorem) also refuses the forms of its kind that differ from it only
in config items (`decide` denies `decide +kernel`), and is "not allowed in this exercise"
(open-03-03-decide-deny-message, open-06-04-deny-shares-kind, open-10-01-simp-lesson §4). -/
def tacticProblem (inp : PolicyInput) (t : WTactic) (own : Array String := #[]) : Option String :=
  -- a tactic the file itself declares (a learner `macro`, `syntax` or `elab`, chapter 43 on) is
  -- the registry's `macro-defined` entry, whatever its parser kind
  let t := if own.contains t.kind then { t with kind := fileSyntaxKind } else t
  -- a conv-mode word (`lhs`, `rhs`, `arg`, `enter`, `pattern`, conv `rw` and `simp only`) is a
  -- form of the `conv` that holds it, judged with it and named as inside it (open-40-engine-requests §2)
  let t := if t.kind.startsWith "Lean.Parser.Tactic.Conv." && t.kind != "Lean.Parser.Tactic.Conv.conv" &&
      !inp.structural.kinds.contains t.kind then
      { t with kind := "Lean.Parser.Tactic.Conv.conv", text := s!"{excerpt t.text}` inside `conv",
               shape := { t.shape with config := #[] } } else t
  let t := { t with text := if t.text.endsWith "` inside `conv" then t.text else excerpt t.text }
  let avail (e : TacticEntry) := inp.cfg.tacticsAllow.contains e.id ||
    availableOnEveryPath inp.paths e.introducedBy inp.lesson
  let deny := inp.cfg.tacticsDeny ++ (inp.cfg.tacticsDenyByName.filter (nameMatches ·.1 t.decl)).flatMap (·.2)
  let entries := inp.tactics.entries.filter (·.kind == t.kind)
  let open_ := entries.filter avail
  let noConfig := { t.shape with config := #[] }
  -- a denied entry takes the forms of its kind that differ only in config items with it
  -- (`decide` denies `decide +kernel`), never another form (`simp` leaves `simp only`); a denied
  -- config variant (`decide-kernel`) refuses only the forms that use its config items, never the
  -- plain tactic (open-23-engine-requests §5)
  let deniedBy := fun (e : TacticEntry) =>
    if e.predicate.config.isEmpty then e.predicate.admits noConfig
    else e.predicate.admits t.shape && t.shape.config.any e.predicate.config.contains
  if deny.any fun d => d == t.kind || entries.any fun e => e.id == d && deniedBy e then
    some s!"`{t.text}` is not allowed in this exercise"
  else if let some (_, name) := searchTactics.find? (·.1 == t.kind) then
    some s!"`{t.text}` searches and prints a suggestion; replace `{name}` by the line it printed, so that your file holds the proof itself"
  else if inp.structural.kinds.contains t.kind then none
  else if !inp.tactics.entries.any (·.kind == t.kind) then
    if t.text.startsWith "push_neg" then
      some s!"`{t.text}` is deprecated on this version of Mathlib; write `push Not` (the same move, 30-01)"
    else
    if t.kind == "Lean.Parser.Tactic.match" then
      some s!"`{t.text}`: a `match` inside `by` is not a tactic this course teaches; write `cases e with | … => …` (08-03) instead"
    else
    some s!"`{t.text}` is not a tactic this course teaches, so it cannot be used here"
  else if entries.isEmpty then some s!"`{t.text}` is not allowed in this exercise"
  else if open_.any (·.predicate.admits t.shape) then none
  -- the same form in both registries (`ext` in core at 21-02, in math at 32-01 on the math paths):
  -- each path may take it from either entry
  else if availableOnEveryPath inp.paths ((entries.filter (·.predicate.admits t.shape)).flatMap (·.introducedBy)) inp.lesson then none
  else if open_.any (·.predicate.admits noConfig) then
    let bad := t.shape.config.filter fun c => !open_.any (·.predicate.config.contains c)
    some s!"this option is not available yet: `{", ".intercalate bad.toList}` in `{t.text}`"
  else if entries.any (·.predicate.admits t.shape) then
    -- the lessons of the forms that fit this node only (`rw … at` is 07-03, not 07-02 and 07-03:
    -- open-07-engine-requests §4)
    -- the alternative only when every tactic it names is available here
    let alt := match (entries.filter (·.predicate.admits t.shape))[0]?.bind (tacticAlternative ·.id) with
      | some (needs, a) =>
        if needs.all fun id => !deny.contains id && inp.tactics.entries.any fun e => e.id == id && avail e then s!"; {a}" else ""
      | none => ""
    some s!"`{t.text}` {notYet inp ((entries.filter (·.predicate.admits t.shape)).flatMap (·.introducedBy))}{alt}"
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
  -- the pattern of a `macro_rules`/`elab_rules` alternative (left of its `=>`) is part of the
  -- command, so a denied quotation kind refuses quotations in bodies only (open-44-deny-namespaces §3)
  let rules := w.syntaxNodes.filter fun m => m.kind == "Lean.Parser.Command.macro_rules" || m.kind == "Lean.Parser.Command.elab_rules"
  let inRulePattern := fun (n : WSyntaxNode) =>
    let line := inp.source[n.range.line - 1]?.getD ""
    (Text.trim line).startsWith "|" && n.range.col < ((line.splitOn "=>").headD line).length &&
      rules.any fun m => m.range.line ≤ n.range.line && n.range.endLine ≤ m.range.endLine
  let hits := nodes.filterMap fun n =>
    let denied := (cfg.constructsDeny ++ (cfg.constructsDenyByName.filter (nameMatches ·.1 n.decl)).flatMap (·.2))
    if inRulePattern n then none else (denied.find? (kindOf · == n.kind)).map (n, ·)
  -- one line per outermost span, naming every denied construct inside it (§6.2)
  let le := fun (a b c d : Nat) => a < c || (a == c && b ≤ d)
  let within := fun (a b : Range) => le b.line b.col a.line a.col && le a.endLine a.endCol b.endLine b.endCol
  for (n, _) in hits do
    if hits.any fun (m, _) => m.range != n.range && within n.range m.range then continue
    let ds := ((hits.filter fun (m, _) => within m.range n.range).map (·.2)).toList.eraseDups
    let what := (quoteAt inp.source n.range).map (s!"`{·}`") |>.getD s!"`{ds.headD ""}`"
    unless out.any (·.2.2.startsWith what) do
      out := out.push (n.decl, n.range.line, s!"{what} ({", ".intercalate (ds.map (s!"`{·}`"))}) is not allowed in this exercise")
  -- a library constant named in `constructs_deny` (open-08-engine-requests §2): refused wherever
  -- an identifier of the learner's lines resolved to it
  for k in w.constants.filter (fun k => mine k.part k.range && !k.inFile) do
    let denied := (cfg.constructsDeny ++ (cfg.constructsDenyByName.filter (nameMatches ·.1 k.decl)).flatMap (·.2))
    -- `"Lean.Elab.Tactic.*"` denies every constant under the namespace but those `constructs_allow`
    -- names, so a new entry point of a tactic is refused by default (open-44-deny-namespaces §1)
    let underDenied := !cfg.constructsAllow.contains k.name &&
      denied.any fun d => d.endsWith ".*" && k.name.startsWith (d.dropEnd 1).toString
    if (denied.contains k.name || underDenied) && !out.any (·.2.1 == k.range.line) then
      out := out.push (k.decl, k.range.line, s!"`{k.name}` is not allowed in this exercise")
  -- term-only theorems: no `by`, no tactic
  for thm in cfg.termOnly do
    let bys := (nodes.filter fun n => nameMatches thm n.decl && n.kind == "Lean.Parser.Term.byTactic").map (·.range.line)
    let ts := (tacs.filter fun t => nameMatches thm t.decl).map (·.range.line)
    if let some l := (bys ++ ts).toList.min? then
      out := out.push (thm, l, s!"`{short thm}` asks for a term: write your part without `by` and without tactics")
  -- required tactics, per theorem: an occurrence inside `try`, `first`, `repeat`, `any_goals`,
  -- `all_goals`, `<|>` or `iterate` may never run, so it does not count (regression red team)
  -- (`all_goals`/`any_goals` run their tactic on goals: one that ran there counts,
  -- open-10-04-try-workflow §2)
  let mayNotRun := fun (k : String) => ["Try", "first", "Repeat", "<|>", "terate"].any fun w => (k.splitOn w).length > 1
  let before := fun (a b c d : Nat) => a < c || (a == c && b ≤ d)
  let inside := fun (r o : Range) => before o.line o.col r.line r.col && before r.endLine r.endCol o.endLine o.endCol && r != o
  -- and a tactic Lean never ran does not count either: `exact h <;> constructor` writes
  -- `constructor` but runs it on no goal (regression red team 2)
  let runs := fun (t : WTactic) => t.ran && !tacs.any fun (o : WTactic) => mayNotRun o.kind && inside t.range o.range
  for (thm, ids) in cfg.tacticsRequire do
    for id in ids do
      -- a form named by its id (`cases-eq`, the named split `cases h : e`) needs its shape item, and
      -- every kind that has that item meets it (`rcases h : e with …` too; open-40-engine-requests §7)
      let reqCfg := (inp.tactics.entries.filter (·.id == id)).flatMap (·.predicate.config)
      let kinds := if reqCfg.isEmpty then
          (inp.tactics.entries.filter fun e => e.id == id || e.kind == id || e.name == some id).map (·.kind)
        else (inp.tactics.entries.filter fun e => e.predicate.config.any reqCfg.contains).map (·.kind)
      -- printed as the learner writes it (`push Not`, never the id `push-not`)
      let shown := ((inp.tactics.entries.find? fun e => e.id == id || e.name == some id).bind (·.name)).getD id
      let shown := if reqCfg.contains "(h : e)" then s!"{shown} h : e" else shown
      unless tacs.any fun t => nameMatches thm t.decl && (kinds.contains t.kind || t.kind == id) && runs t &&
          (reqCfg.isEmpty || t.shape.config.any reqCfg.contains) do
        let line := ((w.decls.find? (nameMatches thm ·.name)).bind (·.range)).map (·.line) |>.getD 0
        out := out.push (thm, line, s!"`{short thm}` must use `{shown}` in your part of its proof; this exercise practises that move")
  -- a single tactic, per theorem
  for thm in cfg.oneTactic do
    let ts := tacs.filter fun t => nameMatches thm t.decl && !inp.structural.kinds.contains t.kind
    if ts.size != 1 then
      let at? : Option WTactic := ts[1]? <|> ts[0]?
      out := out.push (thm, (at?.map (·.range.line)).getD 0,
        s!"`{short thm}` asks for one tactic that closes the goal on its own; your part has {ts.size}")
  -- at most N tactics, per theorem
  for (thm, n) in cfg.maxTactics do
    let ts := tacs.filter fun t => nameMatches thm t.decl && !inp.structural.kinds.contains t.kind
    if ts.size > n then
      out := out.push (thm, (ts[n]?.map (·.range.line)).getD 0,
        s!"`{short thm}` asks for at most {n} tactic{if n == 1 then "" else "s"}; your part has {ts.size}")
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
    -- from the clean process: the constants the elaborated proof uses once dead `have`/`let`
    -- bindings are gone, so `h.mp` counts as a use of `h`'s lemma and `have _ := @lemma` does not
    -- (open-23-names-used-dot-notation, open-35-names-used-applied, open-36-requests §11, §14)
    let live := (inp.uses.find? (nameMatches thm ·.decl)).map (·.live)
    for n in names do
      let alts := (n.splitOn " | ").map Text.trim
      -- a name that is no constant of the file (a hypothesis `hq`, a tactic `refine`) keeps the
      -- reading of the written words
      let isConst := fun (a : String) => w.constants.any (nameMatches a ·.name) || (live.getD #[]).any (nameMatches a ·)
      let used := match live with
        | some ks => alts.any fun a => ks.any (nameMatches a ·) || (!isConst a && words.contains a)
        | none => alts.any words.contains
      unless used do
        let part := if (w.decls.find? (nameMatches thm ·.name)).any (·.kind == "def") then "definition" else "proof"
        let what := match alts with
          | [a] => s!"`{a}`"
          | _ => s!"one of {", ".intercalate (alts.map (s!"`{·}`"))}"
        let dead := if live.isSome && alts.any (fun a => isConst a && words.contains a) then "; a name your proof writes but never uses (an unused `have`) does not count" else ""
        out := out.push (thm, (ls[0]?).getD 0, s!"`{short thm}` must use {what} in your part of its {part} (the step the exercise sets up); rebuilding the same fact another way skips the skill{dead}")
  -- `constructs_deny_by_name` follows the learner helpers a theorem cites, as `forbid_local` does:
  -- a denied name written in a helper is refused for the theorem too (open-35-gate-helper-transitivity)
  for (thm, denied) in cfg.constructsDenyByName do
    let cites := fun (d : String) => (w.constants.filter fun k => mine k.part k.range && k.inFile && k.decl == d).map (·.name)
    let mut seen : Array String := #[]
    let mut todo := (w.decls.filter (nameMatches thm ·.name)).map (·.name)
    let mut fuel := 200
    while fuel > 0 && !todo.isEmpty do
      fuel := fuel - 1
      let d := todo.back!
      todo := todo.pop
      if seen.contains d then continue
      seen := seen.push d
      todo := todo ++ cites d
    for h in seen.filter (!nameMatches thm ·) do
      for k in w.constants.filter fun k => mine k.part k.range && !k.inFile && k.decl == h && denied.contains k.name do
        unless out.any (·.2.1 == k.range.line) do
          out := out.push (h, k.range.line, s!"`{k.name}` is not allowed in this exercise (in `{short h}`, which `{short thm}` uses)")
  -- `constructs_deny_types`: a constant the learner's own declarations use whose statement is about
  -- a denied type (from the clean process; the item's supplied declarations excepted)
  for u in inp.uses do
    let some d := w.decls.find? (·.name == u.decl) | continue
    let some r := d.range | continue
    unless (inp.ranges.getD #[(0, inp.source.size)]).any fun (a, b) => a ≤ r.endLine && r.line ≤ b do continue
    for (k, ty) in u.typeHits do
      out := out.push (u.decl, r.line, s!"`{k}` is not allowed in this exercise: its statement is about `{ty}`, which this exercise asks you to work with by hand (used by `{short u.decl}`)")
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
        let what := if (w.decls.find? (nameMatches thm ·.name)).any (·.kind == "def") then "write it" else "prove the step"
        out := out.push (thm, (k?.map (·.range.line)).getD 0,
          s!"`{short thm}` may not use `{short f}` (directly or through a helper): this exercise asks you to {what} yourself")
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
    if let some m := tacticProblem inp t (w.decls.map (·.name)) then raw := raw.push (t.decl, t.range.line, m)
  -- one line per use: of the refused construct nodes on one line, only the outermost is named
  let mut seenLines : Array Nat := #[]
  let nodes := (w.syntaxNodes.filter (fun n => mine n.part n.range)).qsort fun a b =>
    a.range.line < b.range.line || (a.range.line == b.range.line && a.range.col < b.range.col)
  for n in nodes do
    if inp.structural.kinds.contains n.kind || inp.tactics.entries.any (·.kind == n.kind) then continue
    -- a binder inside the notation that holds it is judged with that notation
    if binderSubKinds.contains n.kind && nodes.any fun m =>
        !binderSubKinds.contains m.kind && m.range != n.range && rangeWithin n.range m.range then continue
    if metaSubKind n.kind && nodes.any fun m => metaHolderKinds.contains m.kind && rangeWithin n.range m.range then continue
    -- the parts of an attribute (`Lean.deprecated` in `@[deprecated X (since := …)]`) are judged
    -- with it, by its name (open-46-requests §2: every spelling but the solution's was refused)
    if !isAttributeKind n.kind && nodes.any fun m => m.kind == "Lean.Parser.Term.attrInstance" && rangeWithin n.range m.range then continue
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
          else some s!"`@[{a}]` {notYet inp e.introducedBy}{rule}"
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
        raw := raw.push (n.decl, n.range.line, s!"{termFormShown n.kind tid} {notYet inp (es.flatMap (·.introducedBy))}")
        continue
    let what := match quoteAt inp.source n.range with
      | some q => s!"`{q}`"
      | none => s!"the construct `{n.kind}`"
    -- syntax the graded file itself declares (a `notation`, an `infix`, a `syntax … : term` and
    -- the forms of a category the file declares, an `elab … : term`), by the learner or in the
    -- supplied text: available wherever the commands that declare syntax are, as a file's own
    -- tactic is `macro-defined` (open-43-engine-requests §1, open-44-requests §2b)
    if w.decls.any (·.name == n.kind) then
      let is := (inp.constructs.entries.filter (fileSyntaxCommands.contains ·.id)).flatMap (·.introducedBy)
      if avail is then continue
      seenLines := seenLines.push n.range.line
      raw := raw.push (n.decl, n.range.line, s!"{what}, notation your file declares, {notYet inp is}")
      continue
    -- the name literal's atom outside its quotation is the quotation (open-44-03-requests §1)
    let kind := if n.kind == "name" then "Lean.Parser.Term.quotedName" else n.kind
    let es := inp.constructs.entries.filter (·.kind == some kind)
    if !es.isEmpty && avail (es.flatMap (·.introducedBy)) then continue
    seenLines := seenLines.push n.range.line
    match es with
    | #[] =>
      let alt := if n.kind == "Lean.Parser.Term.dotIdent" then
          -- the constant the leading-dot name resolved to, from the worker's constants
          match w.constants.find? (fun k => k.range.line == n.range.line && k.range.col ≤ n.range.col + 1 &&
              n.range.col ≤ k.range.col) with
          | some k => s!"; write the full name `{k.name}` instead of {what}"
          | none => s!"; write the full name instead of {what} (for example `Or.inl` for `.inl`)"
        else ""
      let alt := alt ++ ((constructRoute n.kind).map (s!"; {·}")).getD ""
      raw := raw.push (n.decl, n.range.line, s!"{what} is not part of the course yet, so it cannot be used here (construct `{prettyKind n.kind}`){alt}")
    | es =>
      -- the registry's key and reading, never the parser's kind name (open-01-engine-messages §1)
      let key := es[0]!.name.getD es[0]!.id
      let reading := (es[0]!.reading.map (s!", read \"{·}\"")).getD ""
      let named := if what == s!"`{key}`" then what else s!"{what} (`{key}`{reading})"
      -- the alternative only when it is itself available here (open-01-review-let-policy-hint)
      let haveOk := inp.tactics.entries.any fun e => e.id == "have" && avail e.introducedBy
      let alt := match termAlternative es[0]!.id with
        | some a => if haveOk then s!"; {a}" else ""
        | none => ""
      let alt := alt ++ ((constructRoute n.kind).map (s!"; {·}")).getD ""
      raw := raw.push (n.decl, n.range.line, s!"{named} {notYet inp (es.flatMap (·.introducedBy))}{alt}")
  -- a case tag (`| zero =>`, `| inl h =>`) names a constructor the learner did not write as a
  -- constant (open-CP1-engine-requests §6): the pattern part of an alternative line, unqualified
  let caseTag := fun (k : WConstant) =>
    let line := inp.source[k.range.line - 1]?.getD ""
    let arrow := ((line.splitOn "=>").headD line).length
    (Text.trim line).startsWith "|" && k.range.col < arrow &&
      !((quoteAt inp.source k.range).getD ".").contains '.'
  -- the head symbol a `push` moves (`Not` in `push Not`) is part of the tactic, not a lemma
  let headArg := fun (k : WConstant) => w.tactics.any fun t =>
    headArgumentTactics.contains t.kind && rangeWithin k.range t.range
  -- the category `tactic` and the parser `ident` a `macro`, `syntax` or `elab` signature names
  -- (`Lean.Parser.Category.tactic`, `Lean.Parser.ident`) are part of the command
  let metaPart := fun (k : WConstant) => k.name.startsWith "Lean.Parser." && w.syntaxNodes.any fun n =>
    metaHolderKinds.contains n.kind && rangeWithin k.range n.range
  -- the name as the learner wrote it, when it is one identifier
  -- (a field after a dot, `xs.filter`, is named in full: `List.filter`)
  let written := fun (k : WConstant) =>
    let afterDot := k.range.col > 0 && ((inp.source[k.range.line - 1]?.getD "").toList.getD (k.range.col - 1) ' ') == '.'
    match quoteAt inp.source k.range with
    | some q => if !afterDot && !q.isEmpty && q.all (fun ch => ch.isAlphanum || ch == '.' || ch == '_' || ch == '\'') then q else k.name
    | none => k.name
  let inMeta := fun (k : WConstant) => w.syntaxNodes.any fun n =>
    metaHolderKinds.contains n.kind && rangeWithin k.range n.range
  -- Lean's deprecation warning on the name's line: the replacement it names, and the lesson that
  -- introduced it when it is available here (`Set.mem_diff` → `Set.mem_sdiff`, 32-01)
  let deprecatedRoute := fun (k : WConstant) (typed : String) => do
    let x ← w.messages.findSome? fun m =>
      if m.range.line == k.range.line && (m.text.splitOn s!"`{typed}`").length > 1 then deprecatedFor? m.text else none
    let es := inp.constructs.entries.filter (·.constant == some x)
    let is := es.flatMap (·.introducedBy)
    if !es.isEmpty && avail is then
      let at_ := ((is.filter (·.readingOnly != some true)).map (·.lesson)).toList.eraseDups
      return s!"`{typed}` is a deprecated alias of `{x}`, which {if at_.isEmpty then "the course" else ", ".intercalate at_} introduced; write `{x}`"
    return s!"`{typed}` is deprecated; Lean names `{x}` in its place, and `{x}` {if es.isEmpty then "is not introduced in the course yet" else notYet inp is}"
  unless inp.cfg.search do
    for k in w.constants.filter (fun k => mine k.part k.range && !caseTag k && !headArg k && !metaPart k) do
      -- the constant behind a numbered projection `(e).1` / `x.2` is the projection construct,
      -- policed by its own kind, even when the constant has a row of its own elsewhere
      -- (`Subtype.property` at 21-02 refused `x.2` on a set's element at 32-02: integrator,
      -- branch fixes 2026-12-02)
      if w.syntaxNodes.any fun n => n.kind == "fieldIdx" && n.range == k.range then continue
      let es := inp.constructs.entries.filter (·.constant == some k.name)
      if es.isEmpty then
        -- a constant the file declares (a supplied definition, a locked theorem, the learner's
        -- own helper, a constructor of a supplied type) is not a library constant, and the
        -- `And.left` behind `(e).1` is the projection construct, policed by its own kind
        if localConstant k || inp.localNames.contains k.name then continue
        if w.syntaxNodes.any fun n => n.kind == "fieldIdx" && n.range == k.range then continue
        -- a library lemma the course has not introduced (chapter 05: `not_or`, `and_or_left`
        -- proved gate laws in one line, open-05-library-constants)
        let isDef := (w.decls.find? (·.name == k.decl)).any (·.kind == "def")
        -- the name exists (Lean resolved it): an honest guess, not a mistake (open-07 §5); it is
        -- echoed as written (`mul_zero`, not `MulZeroClass.mul_zero`), and a deprecated alias of
        -- an introduced name, or a name with a route, says what to write (Phase 5)
        let typed := written k
        if let some m := deprecatedRoute k typed then
          raw := raw.push (k.decl, k.range.line, m)
          continue
        let how := if inMeta k then "write it with what the course has introduced"
          else s!"{if isDef then "write it" else "prove the step"} from what the course has introduced"
        let how := ((nameRoute typed).orElse (fun _ => nameRoute k.name)).getD how
        raw := raw.push (k.decl, k.range.line, s!"`{typed}` is a real library name, but it is not introduced in the course yet, so it cannot be used here; {how}")
      else unless avail (es.flatMap (·.introducedBy)) do
        -- the term `rfl` or `trivial` where the tactic of that name is taught (open-09-term-rfl,
        -- open-03-integrator-requests §1)
        let tac := if ["rfl", "trivial"].contains k.name &&
            inp.tactics.entries.any (fun e => e.id == k.name && avail e.introducedBy) then s!"; write `by {k.name}`, the tactic" else ""
        -- where and on which path it is introduced, never "introduced later" on a path that
        -- has it (mastery-software review, open-41-construct-rows §1)
        let typed := written k
        if let some m := deprecatedRoute k typed then
          raw := raw.push (k.decl, k.range.line, m)
          continue
        let tac := tac ++ (((nameRoute typed).orElse (fun _ => nameRoute k.name)).map (s!"; {·}")).getD ""
        raw := raw.push (k.decl, k.range.line, s!"`{typed}` {notYet inp (es.flatMap (·.introducedBy))}{tac}")
  raw := raw ++ skillProblems inp w mine
  let mut fs := #[]
  for (d, l, m) in raw do
    unless fs.any (fun (f : Finding) => f.line == some l && f.message == m) do
      fs := fs.push (Finding.mk' .policy .fail m (decl := if d.isEmpty then none else some d) (line := some l))
  -- the exercise's reason, once, after its last denied line (open-01-engine-messages §6.1)
  if let some r := inp.cfg.constructsDenyReason then
    let denied := fs.zipIdx.filter fun (f, _) => (f.message.splitOn "is not allowed in this exercise").length > 1
    if let some (_, i) := denied.back? then
      fs := fs.modify i fun f => { f with message := s!"{f.message}: {r}" }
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
private def searchInp : PolicyInput :=
  { inp0 with tactics := { inp0.tactics with entries := inp0.tactics.entries.push (entry "exact?" "Lean.Parser.Tactic.exact?" "05-01") }, cfg := { expect := .pass, search := true } }
#guard statuses searchInp #[tac "Lean.Parser.Tactic.exact?" "exact?"] == #[.fail]
#guard statuses inp0 #[tac "simp" "simp"] == #[.fail]
#guard (checkPolicy inp0 { (default : WorkerOutput) with tactics := #[tac "decide" "decide +kernel" #["+kernel"]] }).map (·.message) ==
  #["this option is not available yet: `+kernel` in `decide +kernel`"]
#guard statuses { inp0 with cfg := { expect := .pass, tacticsDeny := #["exact"] } } #[tac "exact" "exact h"] == #[.fail]
#guard statuses { inp0 with lesson := "23-05", cfg := { expect := .pass, tacticsDeny := #["decide-kernel"] } } #[tac "decide" "decide"] == #[.pass]
#guard statuses { inp0 with lesson := "23-05", cfg := { expect := .pass, tacticsDeny := #["decide-kernel"] } } #[tac "decide" "decide +kernel" #["+kernel"]] == #[.fail]
#guard statuses { inp0 with lesson := "23-05", cfg := { expect := .pass, tacticsDeny := #["decide"] } } #[tac "decide" "decide +kernel" #["+kernel"]] == #[.fail]
#guard statuses { inp0 with lesson := "23-05" } #[tac "omega" "omega", tac "decide" "decide +kernel" #["+kernel"]] == #[.pass]
#guard statuses { inp0 with lesson := "09-09" } #[] == #[.fail]
#guard statuses { inp0 with ranges := some #[(5, 9)] } #[tac "omega" "omega"] == #[.pass]
-- a binder sub-node inside its notation is judged with the notation; alone it is refused
private def sumEntry : ConstructEntry :=
  { id := "big-sum", kind := some "BigOperators.bigsum", constant := none, reading := none,
    meaning := "", demo := "", counts := true, introducedBy := #[{ path := "*", lesson := "05-01" }] }
private def nd (kind : String) (r : Range) : WSyntaxNode := { kind, range := r, decl := "T.t", part := .learner }
#guard (checkPolicy { inp0 with constructs := { inp0.constructs with entries := #[sumEntry] } }
  { (default : WorkerOutput) with syntaxNodes := #[nd "BigOperators.bigsum" ⟨3, 2, 3, 30⟩,
      nd "BigOperators.bigOpBinder" ⟨3, 4, 3, 14⟩] }).map (·.status) == #[.pass]
#guard (checkPolicy { inp0 with constructs := { inp0.constructs with entries := #[sumEntry] } }
  { (default : WorkerOutput) with syntaxNodes := #[nd "BigOperators.bigOpBinder" ⟨3, 4, 3, 14⟩] }).map (·.status) == #[.fail]
-- the `Not` of `push Not` is the tactic's argument, not a library lemma; elsewhere it is one
private def notAt (r : Range) : WConstant := { name := "Not", range := r, decl := "T.t", part := .learner, inFile := false }
private def pushInp : PolicyInput :=
  { inp0 with tactics := { inp0.tactics with entries := inp0.tactics.entries.push (entry "push-not" "Mathlib.Tactic.Push.pushStx" "05-01") } }
private def pushOut (t : WTactic) (k : WConstant) : WorkerOutput :=
  { (default : WorkerOutput) with tactics := #[t], constants := #[k] }
#guard (checkPolicy pushInp (pushOut (tac "Mathlib.Tactic.Push.pushStx" "push Not at h") (notAt ⟨3, 7, 3, 9⟩))).map (·.status) == #[.pass]
#guard (checkPolicy pushInp (pushOut (tac "exact" "exact h") (notAt ⟨4, 7, 4, 10⟩))).map (·.status) == #[.fail]
#guard (match Gap.scan "-- >>> GAP g1 (core): x\ntheorem t : True := by\n  trivial\n-- <<< GAP g1\n",
              Gap.scan "-- >>> GAP g1 (core): x\ntheorem t : True := by\n  sorry -- GAP\n-- <<< GAP g1\n" with
  | .ok l, .ok c => learnerRanges l c == #[(3, 3)]
  | _, _ => false)

end Grade
