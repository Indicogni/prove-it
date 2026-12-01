-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Grade.Lint
import Grade.Policy
import Prove.Ctx
import Prove.Spawn
import Prove.Workspace
import Prove.Output
import Prove.Verdict
import Prove.Course
import Prove.Refine
import Grade.Statement
import Prove.Either
import Prove.Mutation
import Prove.MutationRun
import Prove.Audit
/-!
# Prove.Check
The grading pipeline of `./prove check` (AUTHORING §8.3, §8.5), one function per step, and the
target resolution of `check <ID|file|dir>`. See tools/ARCHITECTURE.md "Grading pipeline".
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

structure CheckOpts where
  sandbox : Bool := false
  /-- Keep the scratch workspace (debugging). -/
  keep : Bool := false
  /-- Grade the protected solution itself (`check --all`): role `reference`, compared with `goal`. -/
  reference : Bool := false
  deriving Repr, Inhabited

/-- Step 1: the protected header, decoded strictly. -/
def loadHeader (p : FilePath) : IO CheckConfig := do
  match ← CheckConfig.load p with
  | .ok c => return c
  | .error e => throw <| IO.userError s!"course problem: {e}"

/-- §8.5 checks 1–3 on one learner file, before anything is elaborated. Returns the findings,
whether the file is still in its starter state (a GAP marker left that no `either` pair exempts,
§7.8), and the state of each `either` pair (`Prove.Either`). -/
def textChecks (cfg : CheckConfig) (f : ItemFiles) (learner solution : String) :
    Array Finding × Bool × Array Either.State := Id.run do
  let mut fs := #[]
  match Gap.overlay solution learner with
  | .ok () => fs := fs.push (Finding.mk' .overlay .pass "only GAP regions were edited")
  | .error e => fs := fs.push (Finding.mk' .overlay .fail e.msg (line := some e.line))
  match Gap.scan learner with
  | .error e => return (fs.push (Finding.mk' .markers .fail e.msg (line := some e.line)), false, #[])
  | .ok scan =>
    let states ← match Either.pairs cfg.either solution, Gap.reconstructChallenge solution >>= Gap.scan with
      | .ok ps, .ok ch => pure (Either.states ps scan ch)
      | .error e, _ => fs := fs.push (Finding.mk' .eitherSlots .fail s!"course problem: {e}"); pure #[]
      | _, .error _ => pure #[]
    let exempt := Either.exemptRegions states
    let left := scan.markersLeft.filter (!exempt.contains ·)
    fs := fs ++ Grade.lintFile cfg f.id.isGate scan
    return (fs, !left.isEmpty, states)

/-- The fragments appended to `Graded.lean` after the learner file (§8.3 step 4): the hidden
fragment (`check.toml` `hidden`, under the solution folder). Mutation probes come later. -/
def appendedFragments (cfg : CheckConfig) (f : ItemFiles) : IO (Array String) := do
  match cfg.hidden with
  | none => return #[]
  | some h =>
    let p := f.solutionDir / h
    unless ← p.pathExists do throw <| IO.userError s!"course problem: missing hidden fragment {p}"
    return #[← IO.FS.readFile p]

/-- `(declaration, lesson)` for each `-- @lesson NN-LL` line followed by a declaration in a hidden
fragment, the name qualified by the fragment's open namespaces (§7.10). Check 16 uses the names to
tell that the fragment ran, and puts the lesson on its failures. -/
def fragmentLessons (text : String) : Array (String × String) := Id.run do
  let lines := Text.splitLines text
  let mut ns : Array String := #[]
  let mut out := #[]
  for h : i in [0:lines.size] do
    let toks := Grade.codeTokens lines[i]
    if toks[0]? == some "namespace" then ns := ns.push (toks[1]?.getD "")
    if toks[0]? == some "end" then ns := ns.pop
    if let some l := Text.dropPrefix? (Text.trim lines[i]) "-- @lesson " then
      let next := Grade.codeTokens (lines[i + 1]?.getD "")
      if ["theorem", "lemma", "def", "abbrev"].contains (next[0]?.getD "") then
        out := out.push (".".intercalate (ns.push (next[1]?.getD "")).toList, Text.trim l)
  return out

#guard fragmentLessons "namespace A.Hidden\n-- @lesson 05-03\ntheorem t : True := trivial\nend A.Hidden\n" ==
  #[("A.Hidden.t", "05-03")]

/-- `((first, last), lesson)` for each `-- @lesson NN-LL` line of a hidden fragment that is not
followed by a declaration (a `#guard_msgs` pin, a `#guard`): the lines from the one after the tag
to the last line before the next blank line or tag (1-based, in the fragment). Check 16 puts the
lesson on a failure inside the span. -/
def fragmentLessonSpans (text : String) : Array ((Nat × Nat) × String) := Id.run do
  let lines := Text.splitLines text
  let mut out := #[]
  for h : i in [0:lines.size] do
    let some l := Text.dropPrefix? (Text.trim lines[i]) "-- @lesson " | continue
    let next := Grade.codeTokens (lines[i + 1]?.getD "")
    if ["theorem", "lemma", "def", "abbrev"].contains (next[0]?.getD "") then continue
    let mut last := i + 1
    while last + 1 < lines.size && !Text.isBlank lines[last + 1]! &&
        !(Text.trim lines[last + 1]!).startsWith "-- @lesson " do
      last := last + 1
    out := out.push ((i + 2, last + 1), Text.trim l)
  return out

#guard fragmentLessonSpans "x\n-- @lesson 05-06\n/-- info: a -/\n#guard_msgs in\n#print axioms t\n\n-- @lesson 05-03\ntheorem u : True := trivial\n" ==
  #[((3, 5), "05-06")]

/-- The lines the learner wrote (check 12 polices only these): each GAP body of the learner file
minus the header lines the challenge keeps. `none` (police every learner line) when a scan fails;
the text checks have already reported that. -/
def policedRanges (learner solution : String) : Option (Array (Nat × Nat)) :=
  match Gap.scan learner, Gap.reconstructChallenge solution >>= Gap.scan with
  | .ok l, .ok c => some (Grade.learnerRanges l c)
  | _, _ => none

/-- Steps 2 and 4: write `Challenge.lean` (reconstructed from the protected solution, never from
the learner's copy) and `Graded.lean`. Returns the learner part's last line and the two texts. -/
def writeWorkspace (ws : Workspace) (cfg : CheckConfig) (f : ItemFiles) (learner solution : String)
    (plan? : Option MutationPlan := none) : IO (Nat × String × String) := do
  let challenge ← match Gap.reconstructChallenge solution with
    | .ok t => pure t
    | .error e => throw <| IO.userError s!"course problem in {f.relDir}: {e.msg} (line {e.line})"
  -- the mutants alone go into the challenge too, so the clean process can compare them (check 17)
  let challenge := match plan? with
    | some p => (gradedText challenge #[p.challengeFragment]).1
    | none => challenge
  IO.FS.writeFile ws.challengeLean challenge
  let probes := match plan? with
    | some p => #[p.gradedFragment]
    | none => #[]
  let (graded, learnerEnd) := gradedText learner ((← appendedFragments cfg f) ++ probes)
  IO.FS.writeFile ws.gradedLean graded
  return (learnerEnd, challenge, graded)

/-- What learner code changed in the workspace while the graded worker ran: files other than the
ones the CLI and the workers write, and a rewritten `Challenge.lean` or `Graded.lean` (red-team
round 3: learner code wrote `Std/Evil.olean` and a new `Graded.lean`, then ran the worker again). -/
def workspaceChanges (ws : Workspace) (challenge graded : String) : IO (Array String) := do
  let known := [ws.challengeLean, ws.gradedLean, ws.challengeOlean, ws.gradedOlean, ws.challengeJson,
    ws.gradedJson, ws.requestJson].filterMap (·.fileName)
  let mut out := (← listDir ws.dir).filter (!known.contains ·) |>.map (s!"`{·}`")
  for (p, text) in [(ws.challengeLean, challenge), (ws.gradedLean, graded)] do
    let now ← try IO.FS.readFile p catch _ => pure ""
    unless now == text do out := out.push s!"`{p.fileName.getD ""}` (rewritten)"
  return out

/-- The challenge worker's files (`.olean` and JSON), read into memory after it exits and before
any learner code runs. -/
abbrev Pinned := Array (System.FilePath × ByteArray)

/-- Did learner code rewrite a pinned file? Each changed file is written back, so the grader still
reads the course's challenge. -/
def restorePinned (pinned : Pinned) : IO Bool := do
  let mut changed := false
  for (p, bytes) in pinned do
    let now ← try IO.FS.readBinFile p catch _ => pure ByteArray.empty
    unless now == bytes do
      changed := true
      IO.FS.writeBinFile p bytes
  return changed

def challengeChangedMessage : String :=
  "the course's challenge files changed while your file was checked: code in your file wrote to the grader's workspace (for example an `#eval` or `run_cmd` that does `IO`); remove that code. The original challenge was restored for this run"

/-- Step 5: elaborate both files, each in its own worker process, each writing its `.olean`. The
challenge runs first and its files are pinned (`Pinned`) before the learner's file starts, so
compile-time I/O in the learner's file cannot replace the challenge unnoticed (red-team round 1);
in a gate the graded worker refuses `IO` evaluation (`--deny-io`), and in every other item it skips
it with a warning (`--skip-io`, red-team round 2). -/
def elaborate (c : Ctx) (ws : Workspace) (cfg : CheckConfig) (f : ItemFiles) (learnerEnd : Nat) :
    IO (ProcResult × ProcResult × Pinned) := do
  let root := some c.layout.root.toString
  let ca : WorkerArgs := { file := ws.challengeLean.toString, out := ws.challengeJson.toString,
                           moduleName := some challengeModule, olean := some ws.challengeOlean.toString,
                           heartbeats := cfg.heartbeats, root, states := false }
  let ga : WorkerArgs := { file := ws.gradedLean.toString, out := ws.gradedJson.toString,
                           moduleName := some gradedModule, olean := some ws.gradedOlean.toString,
                           learnerEnd, heartbeats := cfg.heartbeats, root, states := false,
                           denyIO := f.id.isGate || cfg.banned == .gate,
                           skipIO := !(f.id.isGate || cfg.banned == .gate) }
  let rc ← runWorker c f.pkg ca.toArgs cfg.timeout
  let mut pinned : Pinned := #[]
  for p in [ws.challengeOlean, ws.challengeJson] do
    if ← p.pathExists then pinned := pinned.push (p, ← IO.FS.readBinFile p)
  let rg ← runWorker c f.pkg ga.toArgs cfg.timeout
  return (rc, rg, pinned)

/-- The clean-stage checks, in §8.5 order. -/
def cleanChecks (cfg : CheckConfig) : Array CheckId := Id.run do
  let mut cs := #[CheckId.imports, .kernelReplay, .statementLock, .definitionBodies, .axioms]
  if !cfg.forbidConstants.isEmpty then cs := cs.push .forbiddenConstants
  if !(cfg.learnerDefs.isEmpty && cfg.learnerStatements.isEmpty) then cs := cs.push .vocabulary
  if !cfg.locked.isEmpty then cs := cs.push .hypothesesUsed
  if cfg.witness matches .names _ then cs := cs.push .witnesses
  if !cfg.kills.isEmpty then cs := cs.push .kills
  if cfg.hidden.isSome then cs := cs.push .hiddenChecks
  if cfg.mutation.isSome then cs := cs.push .mutation
  return cs

/-- A digest of a file's bytes, read in chunks (the worker binary is a few hundred megabytes). -/
def fileDigest (p : FilePath) : IO UInt64 := do
  let h ← IO.FS.Handle.mk p .read
  let mut d : UInt64 := 1469598103934665603
  repeat
    let chunk ← h.read 1048576
    if chunk.isEmpty then break
    d := mixHash d (hash chunk)
  return d

/-- The binary that runs the clean grading process. On Linux it is this `prove` process's own
executable (`/proc/<pid>/exe`): it was loaded before any learner code ran, and a running
executable cannot be rewritten in place, so learner code that replaces files on disk cannot swap
the grader (red-team round 2 replaced `prove-worker` with a script that wrote an all-pass report).
Elsewhere it is `prove-worker`, whose digest the caller compares before and after the learner's
file is elaborated. -/
def graderExe (c : Ctx) : IO (FilePath × Bool) := do
  let self : FilePath := s!"/proc/{← IO.Process.getPID}/exe"
  if !System.Platform.isWindows && (← self.pathExists) then return (self, true)
  return (c.workerExe, false)

def graderChangedMessage : String :=
  "the course's worker program (`.lake/build/bin/prove-worker`) changed on disk while your file was checked, and on this system it also grades, so this run could not be graded. Another `./prove` or `lake build` that rebuilt it is the usual cause; run the check again. If it happens every time, code in your file rewrites it: remove that code"

/-- Step 6: the clean grading process on the two `.olean` files. The request is written
before it starts (after the learner's code has finished) and the report comes back on its standard
output. `lessons` were read from the hidden fragment before any learner code ran. -/
def gradeClean (c : Ctx) (ws : Workspace) (cfg : CheckConfig) (f : ItemFiles) (role : String)
    (lessons : Array (String × String)) (lessonSpans : Array ((Nat × Nat) × String))
    (exempt : Array String := #[]) (plan? : Option MutationPlan := none) :
    IO (ProcResult × Option GradeReport) := do
  let req : GradeRequest := {
    v := gradeSchemaVersion, itemId := toString f.id, role, wsDir := ws.dir.toString,
    searchPath := #[], challengeModule, gradedModule,
    challengeOut := ws.challengeJson.toString, gradedOut := ws.gradedJson.toString,
    locked := cfg.locked, kills := cfg.kills,
    witness := (match cfg.witness with | .names ns => ns | _ => #[]),
    learnerDefs := cfg.learnerDefs, learnerStatements := cfg.learnerStatements,
    forbidConstants := cfg.forbidConstants, vocabulary := cfg.vocabulary,
    allowedImports := cfg.importRoots f.pkg, allowedAxioms := cfg.allowedAxioms,
    axiomsByName := cfg.axiomsByName.map fun (n, a) => (n, a.allowed),
    hypothesesAllUsed := cfg.hypothesesChecked, hypothesesOff := cfg.hypothesesOff,
    witnessApplies := cfg.witnessApplies, lessons, lessonSpans, exempt,
    mutants := (plan?.map (·.rows)).getD #[], mutationSpec := (plan?.map (·.specFull)).getD "",
    mutationImpl := (plan?.map (·.implShort)).getD "", mutationProblems := (plan?.map (·.problems)).getD #[],
    forbidVocab := (plan?.map (·.forbid)).getD #[],
    checks := cleanChecks cfg, heartbeats := cfg.heartbeats }
  req.write ws.requestJson
  let (exe, _) ← graderExe c
  let args := ({ request := ws.requestJson.toString, out := "-" } : GradeArgs).toArgs
  let r ← match f.pkg with
    | .core => runWithTimeout exe.toString args none workerEnv cfg.timeout
    | .math => runWithTimeout "lake" (#["env", exe.toString] ++ args) (some (c.layout.root / "math")) workerEnv cfg.timeout
  if r.exitCode != some 0 then return (r, none)
  match Json.parse r.stdout >>= fromJson? with
  | .ok rep => return (r, some rep)
  | .error _ => return (r, none)

def loadJsonAs (α : Type) [FromJson α] (p : FilePath) : IO (Except String α) := do
  unless ← p.pathExists do return .error s!"{p} is missing"
  match Json.parse (← IO.FS.readFile p) >>= fromJson? with
  | .ok a => return .ok a
  | .error e => return .error s!"{p}: {e}"

/-- The `lesson:` of an item's README front matter, if it has one (an AI item or a gate names the
lesson it practises, open-00-requests §5 and §23). -/
def readmeLesson (f : ItemFiles) : IO (Option String) := do
  let p := f.dir / "README.md"
  unless ← p.pathExists do return none
  match FrontMatter.parse (← IO.FS.readFile p) with
  | .ok fm => return (fm.str? "lesson").filter (·.length == 5)
  | .error _ => return none

/-- The lesson whose policy an item follows: its own, or the last lesson of its chapter. -/
def itemLesson (k : Course) (id : ItemId) : Option String :=
  id.lessonId?.orElse fun _ =>
    ((k.lessons.filter fun l => l.id.startsWith (pad2 id.chapter ++ "-") && !l.experimental).back?).map (·.id)

/-- The policy input for a package's registries (math items see core and math entries). -/
def policyInput (c : Ctx) (k : Course) (pkg : Package) (lesson : String) (cfg : CheckConfig)
    (ranges : Option (Array (Nat × Nat)) := none) : IO (Except String Grade.PolicyInput) := do
  let g := (← c.dataRoot) / generatedDirName
  let ld := fun (α : Type) [FromJson α] (n : String) => loadJsonAs α (g / n)
  let pkgs := if pkg == .math then #["core", "math"] else #["core"]
  let mut ts : Array TacticEntry := #[]
  let mut cs : Array ConstructEntry := #[]
  for p in pkgs do
    match ← ld TacticRegistry s!"tactics.{p}.json", ← ld ConstructRegistry s!"constructs.{p}.json" with
    | .ok t, .ok cr => ts := ts ++ t.entries; cs := cs ++ cr.entries
    | .error e, _ | _, .error e => return .error s!"{e}; run ./prove dev tactics and ./prove dev constructs"
  let .ok structural ← ld StructuralKinds "structural-kinds.json"
    | return .error "generated/structural-kinds.json is missing; run ./prove dev constructs"
  let .ok paths := k.pathLists | return .error "site/paths.json could not be expanded"
  return .ok { lesson, paths, cfg, structural, ranges,
               tactics := { v := 1, toolchain := Lean.githash, package := pkg.toString, entries := ts },
               constructs := { v := 1, toolchain := Lean.githash, package := pkg.toString, entries := cs } }

def isReadonly (text : String) : Bool := (Text.splitLines text).take 4 |>.any (Text.trim · == "-- @readonly")

/-- The policy input of check 12, read before any learner code runs (red-team round 2: learner
code rewrote `generated/structural-kinds.json` between elaboration and the policy check). `none`
for a `-- @readonly` file, which is exempt (§3.7 rule 7). -/
def policyFor (c : Ctx) (k : Course) (cfg : CheckConfig) (f : ItemFiles) (lesson : Option String)
    (learner : String) (ranges : Option (Array (Nat × Nat))) : IO (Option (Except String Grade.PolicyInput)) := do
  if isReadonly learner then return none
  let some l := lesson | return some (.error s!"{f.id} belongs to no lesson in chapter.json")
  match ← policyInput c k f.pkg l cfg ranges with
  | .ok inp =>
    let inp := { inp with source := Text.splitLines learner, helpers := Grade.helperRanges learner }
    return some (.ok inp)
  | .error e => return some (.error e)

/-- CLI-stage checks on the graded worker output: 12 (policy). Check 4 (builds) is folded into
`observe`. -/
def cliChecks (pol : Option (Except String Grade.PolicyInput)) (graded : WorkerOutput) : Array Finding :=
  match pol with
  | none => #[]
  | some (.ok inp) => Grade.checkPolicy inp graded
  | some (.error e) => #[Finding.mk' .policy .fail e]

def headerDecls (cfg : CheckConfig) : Array String :=
  cfg.locked.map ("theorem " ++ ·) ++ cfg.learnerDefs.map ("def " ++ ·) ++ cfg.learnerStatements.map ("statement " ++ ·)

def relOf (c : Ctx) (p : FilePath) : String := (relativeTo? c.layout.root p).getD p.toString

def loadKinds (c : Ctx) : IO LeanKinds := do
  liftExceptStr "message kinds" (← LeanKinds.load ({ root := c.engineRoot } : Layout).leanKindsFile)

/-- At most `n` characters of `s`, cut at the end with a note (a crashing worker can print tens of
megabytes of interpreter trace). -/
def capText (s : String) (n : Nat := 20000) : String :=
  if s.length ≤ n then s else (s.take n).toString ++ s!"\n… ({s.length - n} more characters cut)"

/-- Write the raw log (always saved, §8.9): the result, every finding, every learner message in
full, and the workers' standard error (capped). -/
def writeLog (c : Ctx) (id : String) (r : ItemResult) (parts : Array String) : IO Unit := do
  IO.FS.createDirAll c.layout.outDir
  let msgs := r.errors.toList.map fun m => s!"line {m.range.line}:{m.range.col}: {m.severity}: {m.text}"
  IO.FS.writeFile (c.layout.logFile id) ("\n".intercalate
    ((renderText { c with color := false } r) :: "" :: "== findings" ::
      (r.findings.map (toString <| toJson ·)).toList ++ "== learner messages" :: msgs ++
      (parts.map capText).toList) ++ "\n")

/-- The byte-order mark some editors put at the start of a UTF-8 file. -/
def bom : String := "\uFEFF"

/-- A learner file's text, or why it cannot be read as UTF-8 (a learner-side problem, said with
the course-relative path). -/
def readLearnerText (rel : String) (p : FilePath) : IO (Except String String) := do
  let bytes ← IO.FS.readBinFile p
  match String.fromUTF8? bytes with
  | some t => return .ok t
  | none =>
    let utf16 := bytes.size ≥ 2 && ((bytes[0]! == 0xFF && bytes[1]! == 0xFE) || (bytes[0]! == 0xFE && bytes[1]! == 0xFF))
    let what := if utf16 then " (it looks like UTF-16)" else " (it has a byte that is not UTF-8, often from Latin-1 or Windows-1252)"
    return .error s!"{rel} is not saved as UTF-8{what}; save it as UTF-8 in your editor and check again"

/-- A result for a learner file that could not be checked at all. -/
def unreadResult (f : ItemFiles) (cfg : CheckConfig) (lesson : Option String) (rel : String)
    (why : String) (short : String) (check : CheckId := .overlay) : ItemResult :=
  { id := toString f.id, file := rel, decls := headerDecls cfg, lesson, starter := false,
    target := cfg.goal.getD cfg.expect, observed := { failedChecks := #[s!"{check.slug}: {why}"] },
    met := false, findings := #[Finding.mk' check .fail why], log := "", stopped := some short }

/-- The `#eval` and `#guard` lines of the learner part (named when Lean crashed). -/
def evalLines (learner : String) : Array Nat := Id.run do
  let ls := Text.splitLines (Text.blankCommentsAndStrings learner)
  let mut out := #[]
  for h : i in [0:ls.size] do
    let t := Text.trim ls[i]
    if t.startsWith "#eval" || t.startsWith "#guard" then out := out.push (i + 1)
  return out

/-- Unicode spaces Lean does not read as whitespace, which text copied from a web page or a
document often carries: `(line, name)` for each learner line that holds one outside a string. -/
def oddSpaces (learner : String) : Array (Nat × String) := Id.run do
  let names : List (Char × String) := [('\u00A0', "a non-breaking space (U+00A0)"),
    ('\u2009', "a thin space (U+2009)"), ('\u202F', "a narrow non-breaking space (U+202F)"),
    ('\u200B', "a zero-width space (U+200B)"), ('\u3000', "an ideographic space (U+3000)"),
    ('\u2007', "a figure space (U+2007)"), ('\u00AD', "a soft hyphen (U+00AD)")]
  let ls := Text.splitLines learner
  let mut out := #[]
  for h : i in [0:ls.size] do
    if let some (_, n) := names.find? fun (ch, _) => ls[i].toList.contains ch then out := out.push (i + 1, n)
  return out

/-- Learner-part `sorry` that no named declaration carries (an `example`, which has no name):
`(line, label)` for each "declaration uses `sorry`" warning outside every learner declaration
in `named` (red-team round 2: such a file printed "pass … no sorry"). -/
def anonymousSorries (w : WorkerOutput) : Array (Nat × String) :=
  (w.messages.filter fun m => m.part == .learner && m.severity == "warning" &&
      (m.text.startsWith "declaration uses `sorry`" || m.text.startsWith "declaration uses 'sorry'")).filterMap fun m =>
    let inNamed := w.learnerDecls.any fun d =>
      (d.range.map fun r => r.line ≤ m.range.line && m.range.line ≤ r.endLine).getD false
    if inNamed then none else some (m.range.line, s!"example (line {m.range.line})")

/-- The error the "elaborated:" line shows: a parse error when there is one (an "unsolved goals"
that a parse error caused is only its consequence, red-team round 2), or an earlier error on the
parse error's line that explains the syntax (Lean's own explanation of a Lean 3 `cases … with`,
"Invalid syntax …"); else the first error. Other earlier errors on that line ("Missing cases:",
a type mismatch of the part before the parse error) are what the parse error left behind
(red-team round 3). A parse error is the `parse-error` kind, or an untagged message at a single
position (how the parser reports "expected token" and "unknown tactic" on this pin). -/
def primaryError (kinds : LeanKinds) (errs : Array WMessage) : Option WMessage :=
  let es := errs.filter (·.severity == "error")
  let isParse := fun (m : WMessage) => kindOf kinds m == "parse-error" ||
    (m.tag.isEmpty && m.range.line == m.range.endLine && m.range.col == m.range.endCol)
  let before := fun (m a : WMessage) => m.range.line < a.range.line || (m.range.line == a.range.line && m.range.col < a.range.col)
  let earliest := fun (ms : Array WMessage) => ms.foldl (fun (acc : Option WMessage) m =>
    match acc with
    | none => some m
    | some a => if before m a then some m else some a) none
  match earliest (es.filter isParse) with
  | some p =>
    let explains := fun (m : WMessage) => (m.text.splitOn "syntax").length > 1 || (m.text.splitOn "Syntax").length > 1
    (earliest (es.filter fun m => m.range.line == p.range.line && before m p && explains m)).orElse fun _ => some p
  | none => es[0]?

/-- Why a worker ended without its output, from its exit code and standard error, and the short
form for the "not elaborated:" line. `evals` are the file's `#eval`/`#guard` lines. Lean's
"INTERNAL PANIC: out of memory" is named (red-team round 2), like a stack overflow. -/
def stopMessage (exitCode : Option UInt32) (stderr : String) (evals : Array Nat) : String × String :=
  let has := fun (t : String) => (stderr.splitOn t).length > 1
  let lines := s!"line{if evals.size == 1 then "" else "s"} {", ".intercalate (evals.toList.map toString)}"
  let near := if evals.isEmpty then "" else s!" (your file runs code at {lines})"
  if has "out of memory" then
    (if evals.isEmpty then "Lean ran out of memory while checking your file; a very large value or a proof term that keeps growing is the usual cause"
     else s!"Lean ran out of memory while running the `#eval` at {lines}; make the value smaller", "Lean ran out of memory")
  else if exitCode == some 134 || has "Stack overflow" || has "deep recursion" then
    (s!"Lean crashed while checking your file: a stack overflow, from deep recursion or a very large `#eval` result{near}", "Lean stopped early")
  else (s!"the worker stopped without a result{near} (see the raw log)", "Lean stopped early")

#guard (stopMessage (some 1) "INTERNAL PANIC: out of memory\n" #[35]).1 ==
  "Lean ran out of memory while running the `#eval` at line 35; make the value smaller"
#guard (stopMessage (some 134) "Stack overflow detected. Aborting." #[]).2 == "Lean stopped early"
#guard ((stopMessage (some 0) "" #[3, 4]).1.splitOn "lines 3, 4").length > 1

/-- The declaration names of the challenge (the pinned worker output; empty when unreadable). -/
def challengeDeclNames (ws : Workspace) : IO (Array String) := do
  match ← WorkerOutput.load ws.challengeJson with
  | .ok w => return w.decls.map (·.name)
  | .error _ => return #[]

/-- One hidden-check failure per learner declaration that an identifier of the appended part
resolved to, when the challenge does not declare it (a supplied or locked name is meant to be
used; a learner's own one is not): inside the file's namespace a learner's `False` comes before
Lean's, so the course's checks would read the learner's (§7.10 reserves only `<File>.Hidden`). -/
def shadowFindings (w : WorkerOutput) (challenge : Array String) (gradedLines : Array String) : Array Finding := Id.run do
  let own := w.learnerDecls.filter fun d => !challenge.contains d.name && !(d.name.splitOn ".").contains "Hidden"
  let mut out := #[]
  let mut seen : Array String := #[]
  for k in w.constants do
    unless k.part == .appended && !seen.contains k.name do continue
    let some d := own.find? (·.name == k.name) | continue
    seen := seen.push k.name
    let src := ((gradedLines[k.range.line - 1]?.getD "").toList.drop k.range.col |>.take (k.range.endCol - k.range.col))
    let written := String.ofList src
    let line := (d.range.map (·.line))
    out := out.push (Finding.mk' .hiddenChecks .fail
      s!"the course's hidden checks write `{written}`, and inside the file's namespace that name now means your `{(k.name.splitOn ".").getLastD k.name}`{(line.map (s!" (line {·})")).getD ""} instead of the one they mean; give your declaration another name"
      (line := line) (decl := some k.name))
  return out

/-- §8.3 and §8.5 for one learner file of an item. -/
def checkFile (c : Ctx) (k : Course) (f : ItemFiles) (cfg : CheckConfig) (opts : CheckOpts) (kinds : LeanKinds)
    (lesson : Option String) (learnerPath : FilePath) : IO ItemResult := do
  let solPath := f.solutionFor learnerPath
  unless ← solPath.pathExists do throw <| IO.userError s!"course problem: missing solution {relOf c solPath}"
  let solution ← IO.FS.readFile solPath
  let rel := relOf c learnerPath
  let raw ← if opts.reference then pure (.ok solution) else readLearnerText rel learnerPath
  let raw ← match raw with
    | .ok t => pure t
    | .error why => return unreadResult f cfg lesson rel why "the file could not be read as text"
  -- Lean cannot read a byte-order mark: say so once, and grade the rest of the file without it
  let hasBom := raw.startsWith bom
  let learner := if hasBom then (raw.drop 1).toString else raw
  let (textFs, starter, eitherStates) := textChecks cfg f learner solution
  -- the slot left alone in an `either` pair with one answer: its marker, `sorry` and axioms are
  -- not findings (§7.8); everything that uses it still is
  let exemptSlots := Either.exemptSlots eitherStates
  let exemptRegions := Either.exemptRegions eitherStates
  let textFs := if hasBom then textFs.push (Finding.mk' .overlay .fail
      "the file starts with a byte-order mark (an invisible character some editors add), which Lean cannot read; save it as UTF-8 without BOM" (line := some 1))
    else textFs
  let id := toString f.id
  let target := if starter then cfg.expect else cfg.goal.getD cfg.expect
  let base : ItemResult := {
    id, file := rel, decls := headerDecls cfg, lesson, starter, target,
    ai := f.id.kind matches .ai _, observed := {}, met := false, findings := textFs,
    log := relOf c (c.layout.logFile id) }
  -- everything course-controlled that is read after the learner's code runs is read now
  let ranges := policedRanges learner solution
  let pol ← policyFor c k cfg f lesson learner ranges
  let frags ← appendedFragments cfg f
  let lessons := frags.flatMap fragmentLessons
  let lessonSpans := frags.flatMap fragmentLessonSpans
  -- mutation (check 17): the reference run and the probes, from course text, before learner code
  let plan? ← match cfg.mutation with
    | some m => some <$> planMutation c cfg f m solution frags
    | none => pure none
  let (grader, selfGrader) ← graderExe c
  -- only where the worker binary also grades (not Linux) does its content matter to this run
  let digest ← if selfGrader then pure 0 else fileDigest grader
  let ws ← Workspace.create c id
  try
    let (learnerEnd, challengeText, gradedText_) ← writeWorkspace ws cfg f learner solution plan?
    let (rc, rg, pinned) ← elaborate c ws cfg f learnerEnd
    let logs := #["== challenge worker", rc.stderr, "== graded worker", rg.stderr]
    if rc.exitCode != some 0 then
      throw <| IO.userError s!"course problem: the challenge of {id} did not elaborate:\n{capText rc.stderr 4000}"
    let finish : ItemResult → Array String → IO ItemResult := fun r more => do
      -- an axiom line that blames a refused tactic follows the policy lines it points back to
      let rank := fun (f : Finding) => if f.check == .axioms && f.message.startsWith "`" &&
          (f.message.splitOn "(not available yet, see above)").length > 1 then 2 * CheckId.policy.number + 1
        else 2 * f.check.number
      let r := { r with met := r.target.satisfiedBy r.observed && !(r.starter && r.findings.any frameFailure),
                        findings := r.findings.qsort fun a b =>
                          rank a < rank b || (rank a == rank b && a.line.getD 0 < b.line.getD 0) }
      writeLog c id r (logs ++ more); pure r
    if rg.timedOut then
      let why := s!"checking stopped after {cfg.timeout} s, the item's time limit; a loop or a slow `#eval` or `decide` in your file is the usual cause"
      return ← finish { base with observed := { timedOut := true }, stopped := some s!"stopped after {cfg.timeout} s",
                                  findings := base.findings.push (Finding.mk' .builds .fail why) } #[]
    -- a worker that did not end normally wrote no output of its own (red-team round 2: learner code
    -- wrote a forged output and stopped the worker); its exit code is checked as well as the file
    let loaded ← if rg.exitCode == some 0 && (← ws.gradedJson.pathExists) then WorkerOutput.load ws.gradedJson
      else pure (.error "missing")
    let .ok graded := loaded
      | let (msg, short) := stopMessage rg.exitCode rg.stderr (evalLines learner)
        finish { base with observed := { failedChecks := #[s!"builds: {msg}"] }, stopped := some short,
                           findings := base.findings.push (Finding.mk' .builds .fail msg) } #[]
    let changedBefore ← restorePinned pinned
    let wsChanges ← workspaceChanges ws challengeText gradedText_
    -- the worker binary changed during the check. On Linux the grader is this process's own
    -- executable, so the verdict is still the course's and nothing is reported or deleted: another
    -- `./prove` or `lake build` that rebuilt the worker is the usual cause (red-team round 3), and
    -- since round 3 the graded worker runs no learner code that can do `IO` in a gate. Elsewhere the
    -- worker grades: a changed digest means this run cannot be graded, and the file is deleted only
    -- when learner code wrote into the workspace too (so a rebuild by another process is kept)
    let graderChanged ← if selfGrader then pure false
      else pure ((← fileDigest grader) != digest)
    if graderChanged && !wsChanges.isEmpty then try IO.FS.removeFile c.workerExe catch _ => pure ()
    -- a file whose header did not parse has no `.olean` to grade; the parse error says why
    let (rr, report) ← if graded.headerOk && !graderChanged then
        gradeClean c ws cfg f (if opts.reference then "reference" else "learner") lessons lessonSpans exemptSlots plan?
      else pure ({ exitCode := some 0, stdout := "", stderr := "", elapsedMs := 0 }, none)
    let changedAfter ← restorePinned pinned
    let cleanFs := match report with
      | some rep => rep.findings
      | none => if graderChanged then #[Finding.mk' .kernelReplay .fail graderChangedMessage]
          else if !graded.headerOk then #[]
          else #[Finding.mk' .kernelReplay .fail "the clean grading process stopped without a report (see the raw log)"]
    let cleanFs := if changedBefore || changedAfter then
      cleanFs.push (Finding.mk' .statementLock .fail challengeChangedMessage) else cleanFs
    let cleanFs := if wsChanges.isEmpty then cleanFs else
      cleanFs.push (Finding.mk' .kernelReplay .fail
        s!"code in your file wrote to the grader's workspace while it was checked ({", ".intercalate wsChanges.toList}); remove that code (for example an `#eval` that does `IO`)")
    let scan? := (Gap.scan learner).toOption
    let nodeFs := match scan? with
      | some scan => Grade.lintNodes cfg f.id.isGate scan graded textFs
      | none => #[]
    let cliFs := nodeFs ++ cliChecks pol graded
    let rows := (report.map (·.axioms)).getD #[]
    let axs := rows.foldl (fun acc r => acc ++ r.axioms.filter (!acc.contains ·)) #[]
    -- each theorem against its own allow-list (`axioms_by_name`)
    let extra := rows.foldl (fun acc r => acc ++ r.axioms.filter fun a =>
      a != "sorryAx" && !(cfg.allowedAxiomsFor r.decl).contains a && !acc.contains a) #[]
    -- `sorry` comes from the clean process too, not only from the worker's output (red-team round
    -- 2: a forged worker output said "no sorry" while the clean process found `sorryAx`)
    let graded_ := (cfg.locked ++ cfg.kills)
    let cleanSorry := (rows.filter fun r => r.axioms.contains "sorryAx" && graded_.any (nameMatches · r.decl) &&
      !exemptSlots.any (nameMatches · r.decl)).map (·.decl)
    let anon := anonymousSorries graded
    let anonFs := anon.map fun (l, _) => Finding.mk' .axioms .fail
      "this `example` still contains `sorry`; finish it or delete it (a pass means no `sorry` anywhere in the file)" (line := some l)
    let odd := oddSpaces learner
    let spaceFs := if (graded.errors .learner).isEmpty then #[] else match odd[0]? with
      | none => #[]
      | some (l, n) =>
        let where_ := if odd.size == 1 then s!"line {l} contains" else
          s!"lines {", ".intercalate (odd.toList.map (toString ·.1))} contain"
        #[Finding.mk' .builds .fail s!"{where_} {n}, which Lean does not read as a space (text copied from a web page often has it); retype that whitespace with ordinary spaces" (line := some l)]
    -- a learner declaration that a name in the course's appended checks resolved to (red-team
    -- round 3: `def False` in the file's namespace became the `False` of the hidden witness)
    -- (a fragment moved to another namespace, or a name under `Hidden`, has its own finding)
    let moved := cleanFs.any fun f => f.check == .hiddenChecks && f.status == .fail &&
      ((f.message.splitOn "it ran as `").length > 1 || (f.message.splitOn "is under `Hidden`").length > 1)
    let challengeNames ← challengeDeclNames ws
    let shadowFs := if moved then #[] else shadowFindings graded challengeNames (Text.splitLines gradedText_)
    let cleanFs := if shadowFs.isEmpty then cleanFs else
      shadowFs ++ cleanFs.filter fun f => !((f.check == .hiddenChecks || f.check == .witnesses) && f.status == .fail)
    let (findings, progress) :=
      refineFindings scan? graded (Text.splitLines learner) starter (textFs ++ cleanFs ++ cliFs ++ anonFs ++ spaceFs)
        (shippedPass := cfg.expect == .pass) (exempt := exemptRegions)
    -- check 18: each answered `either` pair against the slot the solution proves
    let declRange := fun (n : String) => (graded.learnerDecls.find? (nameMatches n ·.name)).bind (·.range)
    let errLines := (graded.errors .learner).map (·.range.line)
    let slotPasses := fun (n : String) =>
      !findings.any (fun f => f.status == .fail && f.decl.any fun d => nameMatches n d || nameMatches d n) &&
      !(graded.sorryDecls .learner).any (nameMatches n ·) && !cleanSorry.any (nameMatches n ·) &&
      (declRange n).isSome && !((declRange n).any fun r => errLines.any fun l => r.line ≤ l && l ≤ r.endLine)
    let findings := findings ++ Either.findings eitherStates slotPasses fun n => (declRange n).map (·.line)
    let refuted := Either.refuted eitherStates slotPasses
    -- a line of the appended checks means nothing in the learner's file; their messages say where
    let findings := findings.map fun f => if f.line.any (· > learnerEnd) then { f with line := none } else f
    let obs := observe kinds graded findings rr.timedOut extra
    let sorryAll := obs.sorryDecls ++ (cleanSorry ++ anon.map (·.2)).filter (!obs.sorryDecls.contains ·)
    let obs := { obs with sorryDecls := sorryAll.filter (fun d => !exemptSlots.any (nameMatches · d)),
                          refutedSlots := refuted }
    -- the `sorry` warning of a slot left alone is the starter's, not the learner's
    let shown := graded.learnerMessages.filter fun m => !(m.severity == "warning" &&
      (m.text.startsWith "declaration uses `sorry`" || m.text.startsWith "declaration uses 'sorry'") &&
      exemptSlots.any fun n => (declRange n).any fun r => r.line ≤ m.range.line && m.range.line ≤ r.endLine)
    -- information messages (`#eval` values) are kept for the raw log only on the learner's own
    -- lines: a supplied `#eval` may print the item's answer (open-00-requests §29)
    let inGap := fun (l : Nat) => (scan?.map fun sc => sc.regions.any fun r => r.openLine < l && l < r.closeLine).getD true
    let shown := shown.filter fun m => m.severity != "information" || inGap m.range.line
    let valueItem := cfg.locked.isEmpty && cfg.kills.isEmpty && cfg.learnerStatements.isEmpty
    finish { base with findings, axioms := axs.filter (· != "sorryAx"), errors := shown,
                       hideLog := starter && valueItem,
                       primary := primaryError kinds (graded.errors .learner), progress, observed := obs }
      #["== grader", rr.stderr]
  finally
    unless opts.keep do ws.remove

/-- The learner files of an item: the `.lean` files of its solution mirror, the hidden fragment
excluded. -/
def expectedFiles (cfg : CheckConfig) (f : ItemFiles) : IO (Array String) := do
  return (← listDir f.solutionDir).filter fun n =>
    n.endsWith ".lean" && !n.startsWith "." && cfg.hidden != some n

/-- One item: every learner file, graded together (§7.8: once any file left its starter state,
a file still in starter state counts as not met). Only the files the solution mirror has are
graded; another `.lean` file in the folder gets advice, a missing one fails (both learner-side). -/
def checkItem (c : Ctx) (f : ItemFiles) (opts : CheckOpts) : IO (Array ItemResult) := do
  let cfg ← loadHeader f.checkToml
  let expected ← expectedFiles cfg f
  let audit := f.solutionDir / auditFile
  let hasAudit ← audit.pathExists
  let answers := f.solutionDir / answersFile
  let hasAnswers ← answers.pathExists
  if expected.isEmpty && !hasAudit && !hasAnswers then throw <| IO.userError s!"course problem: no .lean file in {relOf c f.solutionDir}"
  let kinds ← loadKinds c
  let k ← loadCourse c
  -- the README's `lesson:` wins (an AI item practises one lesson); else the ID's, else the
  -- chapter's last lesson
  let lesson := (← readmeLesson f).filter (fun l => (k.lesson? l).isSome) |>.orElse fun _ => itemLesson k f.id
  let present := f.leanFiles.map (·.fileName.getD "")
  let extra := present.filter (!expected.contains ·)
  let mut rs := #[]
  for n in expected do
    if present.contains n || opts.reference then
      rs := rs.push (← checkFile c k f cfg opts kinds lesson (f.dir / n))
    else
      let renamed := extra.find? (·.toLower == n.toLower)
      let why := match renamed with
        | some r => s!"{n} is missing from {f.relDir}; you renamed it to {r}: rename it back to {n}"
        | none => s!"{n} is missing from {f.relDir}; restore it from the course (for example `git checkout -- {f.relDir}/{n}`)"
      rs := rs.push (unreadResult f cfg lesson s!"{f.relDir}/{n}" why "the file is missing")
  -- the audit verdicts (§5.1 kind 8), graded with the item's other files
  if hasAudit then
    let learnerAudit := if opts.reference then audit else f.dir / auditFile
    rs := rs.push (← gradeAudit c f lesson learnerAudit audit s!"{f.relDir}/{auditFile}")
  if hasAnswers then
    let learnerAnswers := if opts.reference then answers else f.dir / answersFile
    rs := rs.push (← gradeAnswers c f lesson learnerAnswers answers s!"{f.relDir}/{answersFile}")
  let notes := extra.map (fun n =>
    Finding.mk' .overlay .advice s!"{n} is not part of {f.id}, so it was not checked; move it out of {f.relDir} if it is a scratch file") ++
    f.copies.map fun d =>
      Finding.mk' .overlay .advice s!"{d} looks like a copy of {f.id}'s folder; it was not checked (the course's folder {f.relDir} was)"
  if let some r0 := rs[0]? then rs := rs.set! 0 { r0 with findings := r0.findings ++ notes }
  if rs.size > 1 && rs.any (!·.starter) then
    return rs.map fun r => if r.starter then { r with met := false } else r
  return rs

/-! ## Plain files (demos, examples, scratch) -/

/-- Elaborate a file that is not part of an item and compare it with its sidecar
`<Stem>.check.toml` (`expect`), or with `pass` when there is none. -/
def checkPlainFile (c : Ctx) (path : FilePath) (states : Bool := false) (pkg? : Option Package := none) :
    IO (ItemResult × WorkerOutput) := do
  let rel := relOf c path
  let pkg := pkg?.getD (if rel.startsWith "math/" then Package.math else .core)
  let side := path.withExtension "check.toml"
  let cfg ← if ← side.pathExists then loadHeader side else pure { expect := .pass }
  let kinds ← loadKinds c
  let id := (factKeyOf? rel).getD rel
  let ws ← Workspace.create c ((path.fileStem.getD "file"))
  try
    let a : WorkerArgs := {
      file := path.toString, out := (ws.dir / "file.worker.json").toString, moduleName := path.fileStem,
      heartbeats := cfg.heartbeats, root := some c.layout.root.toString, states }
    let r ← runWorker c pkg a.toArgs cfg.timeout
    let w ← if r.timedOut then pure default else liftExceptStr "worker" (← WorkerOutput.load (ws.dir / "file.worker.json"))
    let axs := (w.learnerDecls.foldl (fun acc d => acc ++ d.axioms.filter (!acc.contains ·)) #[])
    let extra := w.learnerDecls.foldl (fun acc d => acc ++ d.axioms.filter fun a =>
      a != "sorryAx" && !(cfg.allowedAxiomsFor d.name).contains a && !acc.contains a) #[]
    let obs : Observed := if r.timedOut then { timedOut := true } else observe kinds w #[] false extra
    let res : ItemResult := {
      id, file := rel, starter := false, target := cfg.expect, observed := obs,
      met := cfg.expect.satisfiedBy obs, findings := #[], axioms := axs.filter (· != "sorryAx"),
      errors := w.learnerMessages, log := "",
      showInfo := rel.startsWith "my-proofs/" || rel.startsWith "math/my-proofs/" }
    return (res, w)
  finally
    ws.remove

/-! ## Targets -/

/-- The item ID of an item folder, from its path relative to the course root. -/
def itemIdOfRel? (rel : String) : Option String := do
  let cs := (rel.splitOn "/").filter (· != "")
  let cs := if cs.headD "" == "math" then cs.drop 1 else cs
  guard (cs.headD "" == "chapters")
  let nn := String.ofList ((cs.getD 1 "").toList.take 2)
  let sub := (cs.drop 2)
  let first := fun (s : String) => (s.splitOn "-").headD ""
  let s ← match sub with
    | ["review"] => some s!"{nn}-review"
    | ["gate"] => some s!"{nn}-gate"
    | ["gate", "twin"] => some s!"{nn}-gate-twin"
    | ["ai", d] => some s!"{nn}-ai{first d}"
    | ["exercises", d] =>
      match d.splitOn "-" with
      | "mx" :: _ => some s!"{nn}-mx"
      | ll :: k :: _ => some s!"{nn}-{ll}-{k}"
      | _ => none
    | _ => none
  (ItemId.parse? s).map toString

#guard itemIdOfRel? "chapters/05-connectives/exercises/02-ex1-or-swap" == some "05-02-ex1"
#guard itemIdOfRel? "math/chapters/31-n/exercises/02-ex1m-x" == some "31-02-ex1m"
#guard itemIdOfRel? "chapters/05-connectives/gate/twin" == some "05-gate-twin"
#guard itemIdOfRel? "chapters/05-connectives/ai/2-vacuous" == some "05-ai2"

inductive Job where
  | item (f : ItemFiles)
  | file (p : FilePath)
  /-- A folder that was not checked, with the advice line that says why. -/
  | skipped (why : String)
  deriving Inhabited

/-- The item a stray folder looks like a copy of (`…/01-ex1-and-swap` in chapter 05 gives
`05-01-ex1`), for the advice line. -/
def copyOf? (chapter : Option Nat) (name : String) : Option String := do
  let nn ← chapter
  match name.splitOn "-" with
  | ll :: k :: _ => (ItemId.parse? s!"{pad2 nn}-{ll}-{k}").map toString
  | _ => none

/-- Every item folder (holding `check.toml`) and plain `.lean` file under `dir`. Symbolic links
are not followed, and a folder holding `check.toml` that is not an item folder of the course (a
copied `exercises-original/…`) is skipped with advice instead of stopping the whole check
(red-team round 2). -/
partial def jobsUnder (c : Ctx) (dir : FilePath) : IO (Array Job) := do
  let rel := relOf c dir
  if ← (dir / "check.toml").pathExists then
    -- an item folder is graded as its item or not at all, never file by file
    let some id := itemIdOfRel? rel >>= ItemId.parse?
      | let cs := (rel.splitOn "/").filter (· != "")
        let cs := if cs.headD "" == "math" then cs.drop 1 else cs
        let ch := (String.ofList ((cs.getD 1 "").toList.take 2)).toNat?
        let like := (copyOf? ch ((rel.splitOn "/").getLastD "")).map (s!" of {·}") |>.getD " of an item folder"
        return #[.skipped s!"{rel} looks like a copy{like}; it was not checked"]
    let item ← match ← resolveItem c.layout id with
      | .ok f => pure (if f.dir.normalize == dir.normalize then #[Job.item f]
          else #[.skipped s!"{rel} looks like a copy of {id}; it was not checked (the course's folder {f.relDir} was)"])
      | .error _ => pure #[]
    let twin ← if ← (dir / "twin").isDir then jobsUnder c (dir / "twin") else pure #[]
    return item ++ twin
  let mut out := #[]
  for n in ← listDir dir do
    let p := dir / n
    if n == "solutions" || n.startsWith "." then continue
    if (← p.symlinkMetadata).type == .symlink then continue
    if ← p.isDir then out := out ++ (← jobsUnder c p)
    else if n.endsWith ".lean" then out := out.push (.file p)
  return out

/-- Every item of the course: its ID and its learner files' stems (for "did you mean"). -/
def allItems (c : Ctx) : IO (Array (String × Array String)) := do
  let mut out := #[]
  for p in [Package.core, .math] do
    if ← (c.layout.chaptersDir p).isDir then
      for j in ← jobsUnder c (c.layout.chaptersDir p) do
        if let .item f := j then out := out.push (toString f.id, f.leanFiles.filterMap (·.fileStem))
  return out

/-- "No item `x`": the nearest item ID of the course, the item whose file is named `x`, or the
chapter's item IDs (red-team round 2: a mistyped ID printed "is not an ID, a file or a folder"
with nothing else). -/
def unknownTarget (c : Ctx) (target : String) : IO String := do
  let items ← allItems c
  let t := target.toLower
  let tail := " (`./prove next` names the next item on your path)"
  if let some (i, _) := items.find? fun (_, stems) => stems.any (·.toLower == (t.dropSuffix ".lean").toString) then
    return s!"usage: no item `{target}`; {target} is the file of item {i}: run ./prove check {i}{tail}"
  let scored := items.filterMap fun (i, _) =>
    let d := Grade.editDistance t i
    if d ≤ 2 || (i.endsWith ("-" ++ t) && !t.isEmpty) then some (d, i) else none
  if let some (_, b) := (scored.qsort fun a b => a.1 < b.1)[0]? then
    return s!"usage: no item, file or folder `{target}`; did you mean {b}?{tail}"
  let pre := (target.take 3).toString
  let sameChapter := items.filterMap fun (i, _) => if pre.length == 3 && pre.endsWith "-" && i.startsWith pre then some i else none
  if !sameChapter.isEmpty then
    return s!"usage: no item `{target}`; chapter {target.take 2} has {", ".intercalate sameChapter.toList}{tail}"
  return s!"usage: {target} is not an item ID, a file or a folder{tail}"

/-- Resolve `check`'s argument: an item ID, a lesson or chapter ID, a file or a folder. -/
def resolveJobs (c : Ctx) (target : String) : IO (Array Job) := do
  let item := fun (id : ItemId) => do
    match ← resolveItem c.layout id with
    | .ok f => return #[Job.item f]
    | .error e =>
      let msg ← if e.startsWith "usage:" then pure e else unknownTarget c (toString id)
      throw <| IO.userError msg
  match Target.parse target with
  | some (.item id) => item id
  | some (.chapter nn) =>
    let some (_, d) ← findChapterDir c.layout nn | throw <| IO.userError s!"usage: no chapter folder for {target}"
    return (← jobsUnder c d).filter fun | .file _ => false | _ => true
  | some (.lesson nn ll) =>
    let some (_, d) ← findChapterDir c.layout nn | throw <| IO.userError s!"usage: no chapter folder for {target}"
    let names := (← listDir (d / "exercises")).filter (·.startsWith (pad2 ll ++ "-"))
    names.foldlM (fun acc (n : String) => return acc ++ (← jobsUnder c (d / "exercises" / n))) #[]
  | none =>
    let p ← absPath target
    if ← p.isDir then return ← jobsUnder c p
    unless ← p.pathExists do throw <| IO.userError (← unknownTarget c target)
    let dir := p.parent.getD "."
    -- a file next to a check.toml is always graded as its item, never as a plain file
    if ← (dir / "check.toml").pathExists then
      let some id := itemIdOfRel? (relOf c dir) >>= ItemId.parse?
        | throw <| IO.userError s!"usage: {target} is in an item folder, but {relOf c dir} is not under this course's chapters/ (run ./prove from the course, or give the item ID)"
      return ← item id
    return #[.file p]

/-- Run `f` over `xs` with at most `jobs` at a time, keeping order. -/
def parMap {α β : Type} (jobs : Nat) (xs : Array α) (f : α → IO β) : IO (Array (Except IO.Error β)) := do
  let n := max jobs 1
  let mut out := #[]
  let mut i := 0
  while i < xs.size do
    let ts ← (xs.extract i (i + n)).mapM fun x => IO.asTask (f x) .dedicated
    for t in ts do out := out.push (← IO.wait t)
    i := i + n
  return out

/-- Run jobs, print each result, and return the combined exit code. The same item reached twice
(a chapter check that walks a copy) is checked once. -/
def runJobs (c : Ctx) (jobs : Array Job) (opts : CheckOpts) : IO UInt32 := do
  let jobs := jobs.foldl (fun (acc : Array Job) j => match j with
    | .item f => if acc.any (fun | .item g => g.id == f.id | _ => false) then acc else acc.push j
    | _ => acc.push j) #[]
  let skipped := jobs.filterMap fun | .skipped why => some why | _ => none
  let jobs := jobs.filter fun | .skipped _ => false | _ => true
  for why in skipped do IO.println s!"advice: {why}"
  if jobs.isEmpty then IO.println "nothing to check"; return exitPass
  let rs ← parMap 4 jobs fun
    | .item f => checkItem c f opts
    | .file p => return #[(← checkPlainFile c p).1]
    | .skipped _ => return #[]
  let mut code := exitPass
  let mut starters := 0
  let mut passed := 0
  let mut expected := 0
  let mut notMet := 0
  for (j, r) in jobs.zip rs do
    match r with
    | .error e =>
      let what := match j with | .item f => toString f.id | .file p => relOf c p | .skipped _ => ""
      let m := toString e
      let known := ["course problem", "setup problem", "not implemented", "usage:"].any (m.startsWith ·)
      IO.eprintln s!"{what}: {if known then m else s!"setup problem: {m}"}"
      code := exitSetup
    | .ok results =>
      for x in results do
        let rc ← render c x
        if code != exitSetup then code := max code rc
        if !x.met then notMet := notMet + 1
        else if x.starter then starters := starters + 1
        else if x.target == .pass then passed := passed + 1
        else expected := expected + 1
        if (ItemId.parse? x.id).isSome && !opts.reference then
          -- progress is the learner's convenience: a problem with its file never changes the verdict
          try recordProgress c x.id (some (if !x.met then "fail" else if x.starter then "starter" else "pass"))
          catch e => IO.eprintln s!"note: your progress was not recorded ({e})"
      if results.size > 0 && jobs.size > 1 then IO.println ""
  -- a starter in its starter state and a demo that shows its error are not passes (chapter 05
  -- round 1: "4 met, 0 not met" on untouched starters read as four passes)
  if jobs.size > 1 then
    let exp := if expected == 0 then "" else s!", {expected} as expected"
    IO.println s!"{starters} in starter state, {passed} passed{exp}, {notMet} not met"
  return code

/-- `./prove check <ID|file|dir> [--keep] [--reference]`, `--gate NN [--twin]`. `--reference`
grades the protected solution as `check --all` does (role `reference`, compared with `goal`). -/
def cmdCheck (c : Ctx) (args : List String) : IO UInt32 := do
  let keep := args.contains "--keep"
  let reference := args.contains "--reference"
  let rest := args.filter fun a => !a.startsWith "--"
  let target ← match args.contains "--gate", rest with
    | true, [nn] => pure s!"{nn}-gate{if args.contains "--twin" then "-twin" else ""}"
    | false, [t] => pure t
    | _, _ => throw <| IO.userError "usage: ./prove check <ID|file|dir>"
  runJobs c (← resolveJobs c target) { keep, reference }

/-- `./prove check --all`: every item as shipped (compared with `expect`) and every protected
solution graded as a reference (compared with `goal`), in both packages. -/
def cmdCheckAll (c : Ctx) (_args : List String) : IO UInt32 := do
  let mut jobs := #[]
  for p in [Package.core, .math] do
    if ← (c.layout.chaptersDir p).isDir then jobs := jobs ++ (← jobsUnder c (c.layout.chaptersDir p))
  let items := jobs.filter (· matches .item _)
  let a ← runJobs c jobs {}
  IO.println "\nreference solutions"
  let b ← runJobs c items { reference := true }
  return max a b

end Prove
