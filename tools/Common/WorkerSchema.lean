-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Data.Json
import Common.Basic
/-!
# Common.WorkerSchema
The JSON document `prove-worker` writes for one file (AUTHORING §8.4), and the worker's command
line. The worker (tools/Worker) produces it; the CLI (tools/Prove) and the grader (tools/Grade)
consume it. FROZEN: field changes need a request in tools/ARCHITECTURE.md and a bump of
`workerSchemaVersion`.

Conventions:
* `Range` is `[line, col, endLine, endCol]`: lines 1-based, columns 0-based in codepoints
  (Lean's `Position`).
* `part` is `"learner"` for lines `1..learnerEndLine` and `"appended"` after it (§8.3 step 4).
* Every text field is normalised (§8.10, `Common.Normalize`) before it is written.
* JSON keys are the Lean field names. Every field is always written (arrays may be empty,
  options may be `null`); readers reject a document with a missing field.
-/

namespace Common
open Lean (Json ToJson FromJson toJson fromJson?)

def workerSchemaVersion : Nat := 2

structure Range where
  line : Nat
  col : Nat
  endLine : Nat
  endCol : Nat
  deriving Repr, BEq, Inhabited

instance : ToJson Range := ⟨fun r => toJson #[r.line, r.col, r.endLine, r.endCol]⟩
instance : FromJson Range := ⟨fun j => do
  let xs : Array Nat ← fromJson? j
  if h : xs.size = 4 then return ⟨xs[0], xs[1], xs[2], xs[3]⟩
  else throw "a range is [line, col, endLine, endCol]"⟩

inductive Part where
  | learner
  | appended
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- Which part a line belongs to; `learnerEndLine = 0` means the whole file is the learner's. -/
def Part.ofLine (learnerEndLine line : Nat) : Part :=
  if learnerEndLine == 0 || line ≤ learnerEndLine then .learner else .appended

/-- One message, in file order. -/
structure WMessage where
  /-- `"error"`, `"warning"` or `"information"`. -/
  severity : String
  /-- Lean's message kind (`MessageData.kind`, for example `Tactic.unsolvedGoals` or
  `lean.unknownIdentifier._namedError`), `""` when anonymous. The course kind comes from
  `generated/lean-kinds.json` through `Common.Kinds.classify`. -/
  tag : String
  range : Range
  text : String
  part : Part
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- One declaration the file adds (auxiliary constants such as matchers, `_proof_i`, equation
lemmas and `brecOn` helpers are not listed; the grader reads those from the `.olean`). -/
structure WDecl where
  /-- Full name; a `private` declaration is listed under its user-facing name with `isPrivate`. -/
  name : String
  /-- `theorem`, `def`, `axiom`, `opaque`, `inductive`, `constructor`, `recursor` or `quot`. -/
  kind : String
  /-- The type, pretty-printed with the worker's fixed options. -/
  type : String
  /-- `toString` of `Expr.hash` of the type (stable for one toolchain; never diffed across). -/
  typeHash : String
  /-- Axiom closure by walking terms (never the olean table); a constant that cannot be found is
  listed as `<name>.<missing>` so that every check fails closed. -/
  axioms : Array String
  usesSorry : Bool
  isPrivate : Bool
  /-- From the declaration ranges; `none` when Lean recorded none. -/
  range : Option Range
  part : Part
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- The sub-node shape of one tactic node, for registry predicates (§3.7 rule 2). -/
structure TacticShape where
  only : Bool
  usingClause : Bool
  «generalizing» : Bool
  withClause : Bool
  /-- The location as written (`at h`, `at *`, `at h ⊢`), if any. -/
  location : Option String
  /-- Each config item as written: `+kernel`, `-zeta`, `(config := …)`. -/
  config : Array String
  /-- `cases`/`induction`: is the major premise a hypothesis of an indexed inductive family?
  `none` when not applicable or not readable from the InfoTree. -/
  indexedMajor : Option Bool
  deriving Repr, BEq, Inhabited, ToJson, FromJson

def TacticShape.plain : TacticShape :=
  { only := false, usingClause := false, «generalizing» := false, withClause := false,
    location := none, config := #[], indexedMajor := none }

/-- One tactic node with an original source position (`getPos? (canonicalOnly := true)`),
including tactics in `by` blocks nested in terms. Macro expansions are not listed. -/
structure WTactic where
  /-- Enclosing declaration, `""` when none (for example inside `example`: `"_example"`). -/
  decl : String
  /-- The syntax kind, for example `Lean.Parser.Tactic.simp`. -/
  kind : String
  range : Range
  /-- The source text of the node, first line only, at most 80 characters. -/
  text : String
  shape : TacticShape
  part : Part
  /-- Lean ran (started) this tactic: its InfoTree has a node for it. False for a tactic that is
  only written, such as the right side of `t <;> s` when `t` leaves no goal, or a `first`
  alternative after one that succeeded (check 12 `tactics_require`, regression red team 2). -/
  ran : Bool := true
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- The kind the worker records for a `match` discriminant that names its equation, `h : e` in
`match h : e with` (`Lean.Parser.Term.matchDiscr` with a binder): the form of `cases h : e`
(open-06-cases-with-equation), judged by check 12 with that tactic's entry, never as plumbing. -/
def matchDiscrEqnKind : String := "Lean.Parser.Term.matchDiscr (h : e)"

/-- One command or term syntax node with an original source position (construct policy). -/
structure WSyntaxNode where
  kind : String
  range : Range
  decl : String
  part : Part
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- One identifier written in the source and the constant it resolved to (InfoTree term info). -/
structure WConstant where
  name : String
  range : Range
  decl : String
  part : Part
  /-- The constant was added by this file (its own declarations and the companions Lean generates
  for them), not imported. Check 12 exempts only these from the library-constant rule: a name
  prefix is not evidence (regression red team: `theorem _root_.Classical …` in a gap made every
  `Classical.*` library lemma look like the file's own). -/
  inFile : Bool
  deriving Repr, BEq, Inhabited, ToJson, FromJson

structure WHyp where
  names : Array String
  type : String
  value : Option String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- One goal, as the Infoview shows it (§9.2). -/
structure WGoal where
  /-- Stable per file: `g1`, `g2`, … in order of first appearance (never Lean's internal ids). -/
  mvar : String
  «case» : Option String
  hyps : Array WHyp
  target : String
  /-- The exact `ppGoal` rendering. -/
  text : String
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- One tactic step (§9.2), with the four prototype gaps fixed (§8.4): calc steps labelled,
duplicate `·` nodes collapsed, messages attached, failing steps marked. -/
structure WStep where
  /-- 1-based index within its declaration. -/
  n : Nat
  decl : String
  /-- From an end-of-line `-- @at s1` (§7.5). -/
  anchor : Option String
  /-- `"safe"` or `"choice"` from `-- @safe` / `-- @choice` (§7.5). -/
  label : Option String
  /-- Source text: an alternative by its header (`| succ k ih =>`), a `rw` rule by the rule. -/
  tactic : String
  /-- Display kind: the last component of the syntax kind, or `rwRule`, `alt`, `calcStep`. -/
  kind : String
  range : Range
  before : Array WGoal
  /-- Empty when `failed`. -/
  after : Array WGoal
  failed : Bool
  closed : Array String
  new : Array String
  /-- Indices into `WorkerOutput.messages` of the messages this step produced. -/
  messages : Array Nat
  part : Part
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- The output of an `#eval` (an information message at an `#eval` command), with its anchor. -/
structure WEval where
  anchor : Option String
  range : Range
  text : String
  part : Part
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- One candidate tactic run on the goals before an anchored step (Tactic Predictor, §7.13). -/
structure WCandidate where
  /-- The candidate as the lab model writes it. -/
  tactic : String
  /-- `progress` (goals changed), `closed` (no goal left), `error`, or `no-change` (the same goals,
  as text, as before). -/
  result : String
  /-- The goals after it (empty for `error` and `closed`). -/
  after : Array WGoal
  /-- What Lean said: the error that stopped it, and anything it logged. -/
  messages : Array WMessage
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- The candidates of one anchor, run where the file's own step at that anchor starts. -/
structure WPrediction where
  anchor : String
  decl : String
  /-- The anchored step's range. -/
  range : Range
  before : Array WGoal
  candidates : Array WCandidate
  deriving Repr, BEq, Inhabited, ToJson, FromJson

/-- The whole document for one file. -/
structure WorkerOutput where
  v : Nat
  /-- The file as given on the command line (absolute). -/
  file : String
  /-- The main module name the file was elaborated as (`Challenge`, `Graded`, or a fact key). -/
  moduleName : String
  /-- `Lean.githash` of the toolchain that ran. -/
  toolchain : String
  learnerEndLine : Nat
  imports : Array String
  /-- The header parsed and every import was found. When false, `messages` says why. -/
  headerOk : Bool
  messages : Array WMessage
  decls : Array WDecl
  tactics : Array WTactic
  syntaxNodes : Array WSyntaxNode
  constants : Array WConstant
  /-- Empty when the worker ran with `--no-states`. -/
  steps : Array WStep
  evals : Array WEval
  /-- Tactic Predictor runs (`--predict <model.json>`); empty otherwise. -/
  predictions : Array WPrediction
  /-- The `.olean` written with `--olean`, absolute. -/
  olean : Option String
  heartbeats : Nat
  /-- Wall time of the elaboration; advisory, never diffed or quoted (§8.10). -/
  elapsedMs : Nat
  /-- The worker's peak resident memory in kB (`Common.peakRssKb`); advisory. -/
  peakKb : Nat := 0
  /-- Collectors that did not run because they are still engine stubs (their arrays are empty).
  Any non-empty value makes every verdict fail closed: "engine incomplete". -/
  incomplete : Array String
  deriving Repr, Inhabited, ToJson, FromJson

namespace WorkerOutput

def learnerMessages (w : WorkerOutput) : Array WMessage := w.messages.filter (·.part == .learner)

def errors (w : WorkerOutput) (p : Part) : Array WMessage :=
  w.messages.filter fun m => m.part == p && m.severity == "error"

def firstError? (w : WorkerOutput) (p : Part) : Option WMessage := (w.errors p)[0]?

def learnerDecls (w : WorkerOutput) : Array WDecl := w.decls.filter (·.part == .learner)
def appendedDecls (w : WorkerOutput) : Array WDecl := w.decls.filter (·.part == .appended)

/-- Learner declarations whose axiom closure contains `sorryAx`. -/
def sorryDecls (w : WorkerOutput) (p : Part := .learner) : Array String :=
  (w.decls.filter fun d => d.part == p && d.usesSorry).map (·.name)

def findDecl? (w : WorkerOutput) (name : String) : Option WDecl :=
  w.decls.find? (nameMatches name ·.name)

def stepsOf (w : WorkerOutput) (decl : String) : Array WStep := w.steps.filter (·.decl == decl)

/-- Read and decode a worker output file. -/
def load (path : System.FilePath) : IO (Except String WorkerOutput) := do
  let text ← IO.FS.readFile path
  match Json.parse text with
  | .error e => return .error s!"{path}: not JSON: {e}"
  | .ok j => return (fromJson? j : Except String WorkerOutput).mapError (s!"{path}: " ++ ·)

def write (w : WorkerOutput) (path : System.FilePath) : IO Unit :=
  IO.FS.writeFile path ((toJson w).pretty ++ "\n")

end WorkerOutput

/-- The worker's command line (frozen; built by the CLI, parsed by `Worker.Main`):

```
prove-worker <file.lean> --out <json> [--module <Name>] [--olean <path>] [--learner-end <N>]
             [--heartbeats <N>] [--root <dir>] [--no-states] [--deny-io] [--skip-io]
             [--predict <model.json>]
prove-worker --grade <request.json> --out <report.json>
```

The worker finds imports through the toolchain and `LEAN_PATH` (the CLI runs it under
`lake env` inside `math/` for math items). It runs with `LEAN_BACKTRACE=0`. -/
structure WorkerArgs where
  file : String
  out : String
  /-- Main module name; default: the file stem. -/
  moduleName : Option String := none
  olean : Option String := none
  learnerEnd : Nat := 0
  heartbeats : Nat := heartbeatCap
  /-- The course root, replaced by `<root>` in normalised text. -/
  root : Option String := none
  states : Bool := true
  /-- Refuse to run learner-part code that can do `IO` while the file elaborates: an `#eval` whose
  value is an `IO`-like action, `run_cmd`, `run_elab`, `run_meta` (`Worker.EvalGuard`). The CLI
  sets it for gates (`banned = "gate"`, §7.9 "`#eval` with `IO`"). -/
  denyIO : Bool := false
  /-- The same code is not run, with a warning instead of an error (`--skip-io`): every other
  graded item, where §7.9 makes `#eval` with `IO` a warning (red-team round 2: such code rewrote the
  grader binary and the worker's own output). -/
  skipIO : Bool := false
  /-- A Tactic Predictor model (`--predict <model.json>`, `{anchors: [{anchor, candidates}]}`):
  run each candidate on the goals before the step at each anchor (`WorkerOutput.predictions`).
  Course files only; never set for a learner's graded file. -/
  predict : Option String := none
  deriving Repr, BEq, Inhabited

/-- The grader mode of the same executable: a clean process (§8.3 step 6). -/
structure GradeArgs where
  request : String
  out : String
  deriving Repr, BEq, Inhabited

inductive WorkerCommand where
  | elab (a : WorkerArgs)
  | grade (a : GradeArgs)
  deriving Repr, BEq, Inhabited

def WorkerArgs.toArgs (a : WorkerArgs) : Array String := Id.run do
  let mut xs := #[a.file, "--out", a.out]
  if let some m := a.moduleName then xs := xs ++ #["--module", m]
  if let some o := a.olean then xs := xs ++ #["--olean", o]
  if a.learnerEnd != 0 then xs := xs ++ #["--learner-end", toString a.learnerEnd]
  if a.heartbeats != heartbeatCap then xs := xs ++ #["--heartbeats", toString a.heartbeats]
  if let some r := a.root then xs := xs ++ #["--root", r]
  if !a.states then xs := xs.push "--no-states"
  if a.denyIO then xs := xs.push "--deny-io"
  if a.skipIO then xs := xs.push "--skip-io"
  if let some p := a.predict then xs := xs ++ #["--predict", p]
  return xs

def GradeArgs.toArgs (a : GradeArgs) : Array String := #["--grade", a.request, "--out", a.out]

def WorkerCommand.parse (args : List String) : Except String WorkerCommand := do
  match args with
  | ["--grade", req, "--out", out] => return .grade { request := req, out }
  | file :: rest =>
    if file.startsWith "--" then throw s!"expected a file, found {file}"
    let mut a : WorkerArgs := { file, out := "" }
    let mut rest := rest
    repeat
      match rest with
      | [] => break
      | "--out" :: v :: r => a := { a with out := v }; rest := r
      | "--module" :: v :: r => a := { a with moduleName := some v }; rest := r
      | "--olean" :: v :: r => a := { a with olean := some v }; rest := r
      | "--learner-end" :: v :: r =>
        let some n := v.toNat? | throw s!"--learner-end needs a number, found {v}"
        a := { a with learnerEnd := n }; rest := r
      | "--heartbeats" :: v :: r =>
        let some n := v.toNat? | throw s!"--heartbeats needs a number, found {v}"
        if n > heartbeatCap then throw s!"--heartbeats is capped at {heartbeatCap}"
        a := { a with heartbeats := n }; rest := r
      | "--root" :: v :: r => a := { a with root := some v }; rest := r
      | "--no-states" :: r => a := { a with states := false }; rest := r
      | "--deny-io" :: r => a := { a with denyIO := true }; rest := r
      | "--skip-io" :: r => a := { a with skipIO := true }; rest := r
      | "--predict" :: v :: r => a := { a with predict := some v }; rest := r
      | x :: _ => throw s!"unknown worker argument {x}"
    if a.out.isEmpty then throw "--out <json> is required"
    return .elab a
  | [] => throw "usage: prove-worker <file.lean> --out <json> [options] | --grade <request.json> --out <report.json>"

private def sampleArgs : WorkerArgs :=
  { file := "/w/G.lean", out := "/w/g.json", moduleName := some "Graded",
    olean := some "/w/Graded.olean", learnerEnd := 12, states := false, denyIO := true, skipIO := true,
    predict := some "/m/model.json" }
#guard WorkerCommand.parse sampleArgs.toArgs.toList == .ok (.elab sampleArgs)
#guard (WorkerCommand.parse ({ request := "r.json", out := "o.json" } : GradeArgs).toArgs.toList) ==
  .ok (.grade { request := "r.json", out := "o.json" })
#guard (WorkerCommand.parse ["a.lean"]).toBool == false
#guard (WorkerCommand.parse ["a.lean", "--out", "x", "--heartbeats", "999999"]).toBool == false
#guard Part.ofLine 10 10 == .learner && Part.ofLine 10 11 == .appended && Part.ofLine 0 99 == .learner

end Common
