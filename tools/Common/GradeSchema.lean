-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Data.Json
import Common.Basic
/-!
# Common.GradeSchema
The catalogue of grader checks (AUTHORING §8.5, numbered as there), and the request and report
documents of the clean grading process (`prove-worker --grade`, §8.3 step 6). The CLI writes
the request; tools/Grade reads it and writes the report. FROZEN (tools/ARCHITECTURE.md).
-/

namespace Common
open Lean (Json ToJson FromJson toJson fromJson?)

def gradeSchemaVersion : Nat := 2

/-- The checks of §8.5, in order. -/
inductive CheckId where
  | overlay | markers | syntaxLints | builds | imports | kernelReplay | statementLock
  | definitionBodies | axioms | forbiddenConstants | vocabulary | policy | hypothesesUsed
  | witnesses | kills | hiddenChecks | mutation | eitherSlots | libraryVariants
  deriving Repr, BEq, Inhabited

namespace CheckId

def all : Array CheckId := #[.overlay, .markers, .syntaxLints, .builds, .imports, .kernelReplay,
  .statementLock, .definitionBodies, .axioms, .forbiddenConstants, .vocabulary, .policy,
  .hypothesesUsed, .witnesses, .kills, .hiddenChecks, .mutation, .eitherSlots, .libraryVariants]

/-- The number in §8.5. -/
def number : CheckId → Nat
  | .overlay => 1 | .markers => 2 | .syntaxLints => 3 | .builds => 4 | .imports => 5
  | .kernelReplay => 6 | .statementLock => 7 | .definitionBodies => 8 | .axioms => 9
  | .forbiddenConstants => 10 | .vocabulary => 11 | .policy => 12 | .hypothesesUsed => 13
  | .witnesses => 14 | .kills => 15 | .hiddenChecks => 16 | .mutation => 17
  | .eitherSlots => 18 | .libraryVariants => 19

def slug : CheckId → String
  | .overlay => "overlay" | .markers => "markers" | .syntaxLints => "syntax-lints"
  | .builds => "builds" | .imports => "imports" | .kernelReplay => "kernel-replay"
  | .statementLock => "statement-lock" | .definitionBodies => "definition-bodies"
  | .axioms => "axioms" | .forbiddenConstants => "forbidden-constants"
  | .vocabulary => "vocabulary" | .policy => "policy" | .hypothesesUsed => "hypotheses-used"
  | .witnesses => "witnesses" | .kills => "kills" | .hiddenChecks => "hidden-checks"
  | .mutation => "mutation" | .eitherSlots => "either-slots"
  | .libraryVariants => "library-variants"

def ofSlug? (s : String) : Option CheckId := all.find? (·.slug == s)

/-- Where the check runs. `text`: in the CLI before elaboration; `clean`: in the grading
process on the `.olean` files; `cli`: in the CLI after elaboration, on worker JSON. -/
def stage : CheckId → String
  | .overlay | .markers | .syntaxLints => "text"
  | .builds | .policy | .eitherSlots | .libraryVariants => "cli"
  | _ => "clean"

instance : ToJson CheckId := ⟨fun c => toJson c.slug⟩
instance : FromJson CheckId := ⟨fun j => do
  let s ← j.getStr?
  match ofSlug? s with
  | some c => return c
  | none => throw s!"unknown check `{s}`"⟩

end CheckId

inductive Status where
  | pass
  | fail
  /-- Reported, never failing (the unused-hypothesis advice, §7.8). -/
  | advice
  /-- Not applicable to this item, or not run because an earlier check made it meaningless. -/
  | skipped
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- One reported result. Every check names the line, the declaration and, for gates, the
remediation lesson (§8.5). -/
structure Finding where
  check : CheckId
  status : Status
  decl : Option String
  line : Option Nat
  message : String
  lesson : Option String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

def Finding.mk' (check : CheckId) (status : Status) (message : String)
    (decl : Option String := none) (line : Option Nat := none) (lesson : Option String := none) :
    Finding :=
  { check, status, decl, line, message, lesson }

/-- One mutant the CLI appended to `Graded.lean` (§8.3 step 4, check 17): the definition and its
kill probe, by full name, a hand mutant's `WHAT.md` line and lesson. -/
structure MutantRow where
  name : String
  kill : String
  hand : Bool
  what : String
  lesson : Option String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- What the clean grading process is asked to do. All paths absolute. -/
structure GradeRequest where
  v : Nat
  itemId : String
  /-- `"learner"`, or `"reference"` when CI grades a protected solution (check 13 is then a gate). -/
  role : String
  /-- The scratch workspace holding `Challenge.olean` and `Graded.olean`. -/
  wsDir : String
  /-- Extra search-path entries (the math package's library folders), in order. -/
  searchPath : Array String
  challengeModule : String
  gradedModule : String
  /-- Worker JSON of `Challenge.lean` and of `Graded.lean`. -/
  challengeOut : String
  gradedOut : String
  locked : Array String
  kills : Array String
  witness : Array String
  learnerDefs : Array String
  learnerStatements : Array String
  forbidConstants : Array String
  vocabulary : Array String
  /-- Allowed import roots (check 5). -/
  allowedImports : Array String
  /-- Allowed axioms (check 9). -/
  allowedAxioms : Array String
  /-- Per-theorem allow-lists (`axioms_by_name`): header name, allowed axioms. They replace
  `allowedAxioms` for that theorem. -/
  axiomsByName : Array (String × Array String) := #[]
  hypothesesAllUsed : Bool
  /-- Locked theorems whose unused hypotheses are not reported (`hypotheses` table form). -/
  hypothesesOff : Array String := #[]
  /-- `(witness, theorem)`: the witness's proof term must apply the theorem (`witness_applies`). -/
  witnessApplies : Array (String × String) := #[]
  /-- Locked theorems whose own `sorry` and axioms are not graded: the slot left alone in an
  `either` pair with one answer (§7.8). A theorem that uses one is still graded. -/
  exempt : Array String := #[]
  /-- Check 17: the mutants appended to `Graded.lean` (hand mutants and the killable systematic
  ones), the learner's statement and the implementation, by full name. -/
  mutants : Array MutantRow := #[]
  mutationSpec : String := ""
  mutationImpl : String := ""
  /-- Course problems the CLI's reference run found (a hand mutant the reference statement does
  not kill), reported under check 17. -/
  mutationProblems : Array String := #[]
  /-- Check 11: constants a learner statement or definition may never use, whatever `vocabulary`
  says (the implementation and the mutants, §8.5). -/
  forbidVocab : Array String := #[]
  /-- Check 11: logical-core names this item removes (`vocabulary_deny`, open-12-04-vocabulary §1,
  open-12-gate-requests §1). -/
  vocabularyDeny : Array String := #[]
  /-- Check 11: the vocabulary of one learner definition or statement (`vocabulary_by_name`), in
  place of `vocabulary` for it. -/
  vocabularyByName : Array (String × Array String) := #[]
  /-- Modules compiled into the workspace's `libs/` folder that the graded module may import: the
  library variant of check 19 (`libs`), the learner's modules of `meta = "module"`. -/
  libModules : Array String := #[]
  /-- Check 16: the module the CLI compiled into the workspace, before learner code ran, from the
  protected solution with the hidden fragment appended (`HiddenRef`); each hidden declaration of
  the graded module must state what it states there. Empty: nothing to compare. -/
  hiddenRefModule : String := ""
  /-- Graded declarations whose remediation lesson is known (`-- @lesson NN-LL`), as pairs. -/
  lessons : Array (String × String)
  /-- `((first, last), lesson)`: hidden-fragment lines (1-based, in the fragment) that a
  `-- @lesson NN-LL` tag covers, for checks that are not declarations (`#guard_msgs`, `#guard`). -/
  lessonSpans : Array ((Nat × Nat) × String) := #[]
  /-- `((first, last), message)`: hidden-fragment lines a `-- @msg <text>` tag covers; check 16
  prints the message in place of the failing check's source (`Prove.fragmentMsgSpans`). -/
  msgSpans : Array ((Nat × Nat) × String) := #[]
  /-- Report each learner declaration's live constants (`GradeReport.uses`): `names_used` and the
type-based deny read the elaborated proof, not the written words (open-23-names-used-dot-notation,
open-35-type-based-deny). -/
  liveConstants : Bool := false
  /-- `constructs_deny_types`: a live constant whose type mentions one of these is reported in
  `UseRow.typeHits`. -/
  denyTypes : Array String := #[]
  /-- The checks to run, in order. -/
  checks : Array CheckId
  heartbeats : Nat
  deriving Repr, Inhabited, ToJson, FromJson

/-- Axiom closure of one graded theorem, as the clean process computed it. -/
structure AxiomRow where
  decl : String
  axioms : Array String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- The constants one learner declaration's elaborated value uses after dead `have`/`let`
bindings are removed, following the file's own auxiliary declarations (`f.match_1`, `_proof_1`);
`typeHits`: those whose type mentions a `denyTypes` constant, with it. -/
structure UseRow where
  decl : String
  live : Array String
  typeHits : Array (String × String) := #[]
  deriving Repr, BEq, Inhabited, ToJson, FromJson

structure GradeReport where
  v : Nat
  itemId : String
  findings : Array Finding
  axioms : Array AxiomRow
  elapsedMs : Nat
  uses : Array UseRow := #[]
  /-- The grading process's peak resident memory in kB (`Common.peakRssKb`); advisory. -/
  peakKb : Nat := 0
  deriving Repr, Inhabited, ToJson, FromJson

namespace GradeReport

def failures (r : GradeReport) : Array Finding := r.findings.filter (·.status == .fail)
def passed (r : GradeReport) : Bool := r.failures.isEmpty

def load (path : System.FilePath) : IO (Except String GradeReport) := do
  match Json.parse (← IO.FS.readFile path) with
  | .error e => return .error s!"{path}: not JSON: {e}"
  | .ok j => return (fromJson? j : Except String GradeReport).mapError (s!"{path}: " ++ ·)

def write (r : GradeReport) (path : System.FilePath) : IO Unit :=
  IO.FS.writeFile path ((toJson r).pretty ++ "\n")

end GradeReport

def GradeRequest.load (path : System.FilePath) : IO (Except String GradeRequest) := do
  match Json.parse (← IO.FS.readFile path) with
  | .error e => return .error s!"{path}: not JSON: {e}"
  | .ok j => return (fromJson? j : Except String GradeRequest).mapError (s!"{path}: " ++ ·)

def GradeRequest.write (r : GradeRequest) (path : System.FilePath) : IO Unit :=
  IO.FS.writeFile path ((toJson r).pretty ++ "\n")

#guard CheckId.all.size == 19
#guard (CheckId.all.map (·.number)) == (Array.range 19).map (· + 1)
#guard CheckId.all.all fun c => CheckId.ofSlug? c.slug == some c

end Common
