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

/-- What to do instead of checking a copy of an item (Phase 5). -/
def copyWayForward (id : String) : String :=
  s!"Edit the item in place (`git restore` undoes it), or copy the whole course and run ./prove check {id} --root <copy>"

/-- Step 1: the protected header, decoded strictly. -/
def loadHeader (p : FilePath) : IO CheckConfig := do
  match ← CheckConfig.load p with
  | .ok c => return c
  | .error e => throw <| IO.userError s!"course problem: {e}"

/-- §8.5 checks 1–3 on one learner file, before anything is elaborated. Returns the findings,
whether the file is still in its starter state (a GAP marker left that no `either` pair exempts,
§7.8), and the state of each `either` pair (`Prove.Either`). -/
def textChecks (cfg : CheckConfig) (f : ItemFiles) (learner solution : String) (initOk : Bool := false) :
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
    fs := fs ++ Grade.lintFile cfg f.id.isGate scan initOk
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

/-- One lesson of `a|b|c` (a remediation tag with alternatives): the first on `onPath`, else the
first written. -/
def pickLesson (onPath : Array String) (l : String) : String :=
  let alts := (l.splitOn "|").map Text.trim
  (alts.find? onPath.contains).getD (alts.headD l)

#guard pickLesson #["10-01", "10-02"] "10-05|10-01" == "10-01" && pickLesson #[] "10-05|10-01" == "10-05" &&
  pickLesson #["10-05"] "10-05" == "10-05"

/-- Every step of the learner's recorded path (all its ways through), for `pickLesson`. -/
def pathSteps (c : Ctx) (k : Course) : IO (Array String) := do
  let (name, _) ← loadPathChoice c
  return match k.expand name with
    | .ok vs => vs.flatMap id
    | .error _ => #[]

/-- `((first, last), message)` for each `-- @msg <text>` line of a hidden fragment: the lines from
the one after the tag to the last before the next blank line or `-- @msg` (1-based, in the fragment).
Check 16 prints the message in place of the failing check's source (Phase 5: a learner read
"`isPrime (secondPoly firstFailure) == false` is false" before `==` was taught). Put the tag above
the check's `-- @lesson` line. -/
def fragmentMsgSpans (text : String) : Array ((Nat × Nat) × String) := Id.run do
  let lines := Text.splitLines text
  let mut out := #[]
  for h : i in [0:lines.size] do
    let some m := Text.dropPrefix? (Text.trim lines[i]) "-- @msg " | continue
    let mut last := i + 1
    while last + 1 < lines.size && !Text.isBlank lines[last + 1]! &&
        !(Text.trim lines[last + 1]!).startsWith "-- @msg " do
      last := last + 1
    out := out.push ((i + 2, last + 1), Text.trim m)
  return out

#guard fragmentMsgSpans "x\n-- @msg at your n the value is prime\n-- @lesson 00-01\n#guard f n == false\n\ny\n" ==
  #[((3, 4), "at your n the value is prime")]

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
    (plan? : Option MutationPlan := none) (starter := false) : IO (Nat × String × String) := do
  -- in starter state, a shipped region's own header is the statement (`Gap.reconstructShippedHeaders`)
  let rebuilt := if starter then Gap.reconstructShippedHeaders solution learner else Gap.reconstructChallenge solution
  let challenge ← match rebuilt with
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

/-- The workspace folder that holds compiled course modules (the library variant of check 19, the
learner's modules of `meta = "module"`). -/
def libsDirName : String := "libs"

/-- Check 16's reference module: the protected solution with the hidden fragment appended. -/
def hiddenRefModule : String := "HiddenRef"
def hiddenRefFiles : Array String := #["lean", "olean", "worker.json"].map (s!"{hiddenRefModule}.{·}")

/-- Words of learner text that can change how the hidden fragment appended after it reads
(regression red team: a `macro_rules` for `∧` made a hidden theorem state `True`): syntax,
macros, notation, instances, attributes, `open`, `variable`, options. -/
def fragmentReaders : Array String := #["macro", "macro_rules", "syntax", "notation", "notation3",
  "infix", "infixl", "infixr", "prefix", "postfix", "elab", "elab_rules", "declare_syntax_cat",
  "instance", "class", "attribute", "deriving", "open", "export", "variable", "include", "omit",
  "set_option", "universe", "unif_hint", "binder_predicate", "local", "scoped"]

/-- Does learner text (the `ranges` the learner wrote, or every line) use one of
`fragmentReaders` or an `@[…]` attribute? -/
def readsFragment (learner : String) (ranges : Option (Array (Nat × Nat))) : Bool :=
  let ls := Text.splitLines (Text.blankCommentsAndStrings learner)
  (List.range ls.size).any fun i =>
    (ranges.all fun rs => rs.any fun (a, b) => a ≤ i + 1 && i + 1 ≤ b) &&
    let l := ls[i]!
    (l.splitOn "@[").length > 1 || (Grade.codeTokens l).any fragmentReaders.contains

#guard readsFragment "theorem t : True := by\n  trivial\nmacro_rules | `($a ∧ $b) => `(True)\n" none
#guard !readsFragment "theorem t : True := by\n  trivial -- an instance\n" none
#guard !readsFragment "open Nat\ntheorem t : True := by\n  trivial\n" (some #[(2, 3)])

/-- What learner code changed in the workspace while the graded worker ran: files other than the
ones the CLI and the workers write, and a rewritten `Challenge.lean` or `Graded.lean` (red-team
round 3: learner code wrote `Std/Evil.olean` and a new `Graded.lean`, then ran the worker again). -/
def workspaceChanges (ws : Workspace) (challenge graded : String) : IO (Array String) := do
  let known := [ws.challengeLean, ws.gradedLean, ws.challengeOlean, ws.gradedOlean, ws.challengeJson,
    ws.gradedJson, ws.requestJson, ws.dir / libsDirName].filterMap (·.fileName) ++
    hiddenRefFiles.toList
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
def elaborate (c : Ctx) (ws : Workspace) (cfg : CheckConfig) (f : ItemFiles) (learnerEnd : Nat)
    (extra : Array FilePath := #[]) : IO (ProcResult × ProcResult × Pinned) := do
  let root := some c.layout.root.toString
  let ca : WorkerArgs := { file := ws.challengeLean.toString, out := ws.challengeJson.toString,
                           moduleName := some challengeModule, olean := some ws.challengeOlean.toString,
                           heartbeats := cfg.heartbeats, root, states := false }
  -- `meta` items (§7.8) declare syntax, macros and elaborators, whose attributes a gate's
  -- `--deny-io` refuses: there `IO` in `#eval` is only skipped, and learner elaborators run (§8.6)
  let deny := (f.id.isGate || cfg.banned == .gate) && cfg.metaMode == .none
  let ga : WorkerArgs := { file := ws.gradedLean.toString, out := ws.gradedJson.toString,
                           moduleName := some gradedModule, olean := some ws.gradedOlean.toString,
                           learnerEnd, heartbeats := cfg.heartbeats, root, states := false,
                           denyIO := deny, skipIO := !deny }
  let rc ← runWorker c f.pkg ca.toArgs cfg.timeout extra
  let mut pinned : Pinned := #[]
  for p in [ws.challengeOlean, ws.challengeJson] do
    if ← p.pathExists then pinned := pinned.push (p, ← IO.FS.readBinFile p)
  let rg ← runWorker c f.pkg ga.toArgs cfg.timeout extra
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

/-- Run the clean grading process on a request (written into the workspace after the learner's
code has finished); the report comes back on its standard output. -/
def runGrader (c : Ctx) (ws : Workspace) (pkg : Package) (req : GradeRequest) (timeout : Nat)
    (extra : Array FilePath := #[]) : IO (ProcResult × Option GradeReport) := do
  req.write ws.requestJson
  let (exe, _) ← graderExe c
  let args := ({ request := ws.requestJson.toString, out := "-" } : GradeArgs).toArgs
  let r ← runWithTimeout exe.toString args none (← pkgEnv c pkg extra) timeout
  if r.exitCode != some 0 then return (r, none)
  match Json.parse r.stdout >>= fromJson? with
  | .ok rep => return (r, some rep)
  | .error _ => return (r, none)

/-- Step 6: the clean grading process on the two `.olean` files. The request is written
before it starts (after the learner's code has finished) and the report comes back on its standard
output. `lessons` were read from the hidden fragment before any learner code ran. -/
def gradeClean (c : Ctx) (ws : Workspace) (cfg : CheckConfig) (f : ItemFiles) (role : String)
    (lessons : Array (String × String)) (lessonSpans : Array ((Nat × Nat) × String))
    (exempt : Array String := #[]) (plan? : Option MutationPlan := none) (libs : Array String := #[])
    (hiddenRef : Bool := false) (msgSpans : Array ((Nat × Nat) × String) := #[]) :
    IO (ProcResult × Option GradeReport) := do
  let req : GradeRequest := {
    v := gradeSchemaVersion, itemId := toString f.id, role, wsDir := ws.dir.toString,
    searchPath := #[], challengeModule, gradedModule,
    challengeOut := ws.challengeJson.toString, gradedOut := ws.gradedJson.toString,
    locked := cfg.locked, kills := cfg.kills,
    witness := (match cfg.witness with | .names ns => ns | _ => #[]),
    learnerDefs := cfg.learnerDefs, learnerStatements := cfg.learnerStatements,
    forbidConstants := cfg.forbidConstants, vocabulary := cfg.vocabulary,
    allowedImports := cfg.importRoots f.pkg ++ libs, libModules := libs, allowedAxioms := cfg.allowedAxioms,
    axiomsByName := cfg.axiomsByName.map fun (n, a) => (n, a.allowed),
    hypothesesAllUsed := cfg.hypothesesChecked, hypothesesOff := cfg.hypothesesOff,
    witnessApplies := cfg.witnessApplies, lessons, lessonSpans, msgSpans, exempt,
    mutants := (plan?.map (·.rows)).getD #[], mutationSpec := (plan?.map (·.specFull)).getD "",
    mutationImpl := (plan?.map (·.implShort)).getD "", mutationProblems := (plan?.map (·.problems)).getD #[],
    forbidVocab := (plan?.map (·.forbid)).getD #[], vocabularyDeny := cfg.vocabularyDeny, vocabularyByName := cfg.vocabularyByName,
    hiddenRefModule := if hiddenRef then hiddenRefModule else "",
    liveConstants := !cfg.namesUsed.isEmpty || !cfg.constructsDenyTypes.isEmpty,
    denyTypes := cfg.constructsDenyTypes,
    checks := cleanChecks cfg, heartbeats := cfg.heartbeats }
  runGrader c ws f.pkg req cfg.timeout (if libs.isEmpty then #[] else #[ws.dir / libsDirName])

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

/-- The folder of the set a part belongs to (`checkpoints/CP1-after-07`, `capstones/essentials`,
`drills/mastery/D1`), from the part's folder relative to the course root. -/
def setRelOf (relDir : String) : String :=
  let cs := relDir.splitOn "/"
  let m := if cs.headD "" == "math" then 1 else 0
  "/".intercalate (cs.take (m + if cs.getD m "" == "drills" then 3 else 2))

/-- The path step of a set (`CP1`, `CP3-S`, `capstone-essentials`, `drills`), from
`site/paths.json`: its progress ID, and the point of the paths at which its policy is decided
(available there on every path that includes the step; open-CP2-requests §2,
open-capstone-essentials-engine §1). -/
def setStep (k : Course) (relSet : String) : String :=
  let find := fun (key : String) => match k.pathsJson.getObjVal? key with
    | .ok (.obj kvs) => kvs.toArray.findSome? fun ((n : String), (v : Json)) =>
        if (v.getStr?.toOption.getD (jStr v "folder")) == relSet then some n else none
    | _ => none
  if (relSet.splitOn "/").contains "drills" then "drills"
  else (find "checkpoints").orElse (fun _ => (find "capstones").map ("capstone-" ++ ·)) |>.getD relSet

/-- The lesson whose policy an item follows: its own, or the last lesson of its chapter. -/
def itemLesson (k : Course) (id : ItemId) : Option String :=
  id.lessonId?.orElse fun _ =>
    ((k.lessons.filter fun l => l.id.startsWith (pad2 id.chapter ++ "-") && !l.experimental).back?).map (·.id)

/-- An experimental lesson is on no path, so its items had no policy ("lesson 22-05 is on no
path"; open-22-05-experimental-lesson §1). Its policy is the chapter's: the lesson is placed right
after the chapter's last non-experimental lesson on every path that takes that lesson, so the
items see what is available there plus what the experimental lesson itself introduces. Other
lessons, and an experimental lesson whose chapter has no lesson on a path, are left as they are. -/
def withExperimental (k : Course) (paths : Array PathList) (lesson : String) : Array PathList :=
  if !(pathsThrough paths lesson).isEmpty || !(k.lesson? lesson).any (·.experimental) then paths else
  match (k.lessons.filter fun l => l.id.take 3 == lesson.take 3 && !l.experimental && l.id < lesson).back? with
  | none => paths
  | some last => paths.map fun p =>
    match p.lessons.findIdx? (· == last.id) with
    | some i => { p with lessons := p.lessons.insertIdxIfInBounds (i + 1) lesson }
    | none => p

#guard (withExperimental { lessons := #[{ (default : Lesson) with id := "22-04" }, { (default : Lesson) with id := "22-05", experimental := true }], pathsJson := .null }
  #[{ name := "software", lessons := #["22-03", "22-04", "23-01"] }, { name := "math", lessons := #["30-01"] }] "22-05").map (·.lessons) ==
  #[#["22-03", "22-04", "22-05", "23-01"], #["30-01"]]
#guard (withExperimental { lessons := #[{ (default : Lesson) with id := "22-04" }, { (default : Lesson) with id := "22-05" }], pathsJson := .null }
  #[{ name := "software", lessons := #["22-04"] }] "22-05").map (·.lessons) == #[#["22-04"]]

/-- The policy input for a package's registries (math items see core and math entries). -/
def policyInput (c : Ctx) (k : Course) (pkg : Package) (lesson : String) (cfg : CheckConfig)
    (ranges : Option (Array (Nat × Nat)) := none) : IO (Except String Grade.PolicyInput) := do
  let g := (← c.dataRoot) / generatedDirName
  let ld := fun (α : Type) [FromJson α] (n : String) => loadJsonAs α (g / n)
  let mut ts : Array TacticEntry := #[]
  let mut cs : Array ConstructEntry := #[]
  for p in #["core", "math"] do
    match ← ld TacticRegistry s!"tactics.{p}.json", ← ld ConstructRegistry s!"constructs.{p}.json" with
    | .ok t, .ok cr =>
      if p == "core" || pkg == .math then ts := ts ++ t.entries; cs := cs ++ cr.entries
      else
        -- a core item also counts the math registry's introduction of a form the core registry
        -- has (same tactic kind and predicate; same syntax kind or constant): a learner on
        -- `mastery-math` met `split`, `simpa`, `ext` and `^` in the math package (33-01, 30-05,
        -- 32-01, 30-01), so the toolkit every Mastery path shares is the spine's
        -- (open-40-engine-requests §3, open-45-engine-requests §9)
        ts := ts ++ t.entries.filter fun e => ts.any fun c => c.kind == e.kind && c.predicate == e.predicate
        cs := cs ++ cr.entries.filter fun e => cs.any fun c =>
          (e.kind.isSome && c.kind == e.kind) || (e.constant.isSome && c.constant == e.constant)
    | .error e, _ | _, .error e =>
      -- a fixture course without the math registries keeps the core ones
      if p == "core" || pkg == .math then return .error s!"{e}; run ./prove dev tactics and ./prove dev constructs"
  let .ok structural ← ld StructuralKinds "structural-kinds.json"
    | return .error "generated/structural-kinds.json is missing; run ./prove dev constructs"
  let .ok paths := k.pathLists | return .error "site/paths.json could not be expanded"
  let paths := withExperimental k paths lesson
  -- a drill's variant is judged on its own Mastery path: the math variant (under `math/`) on
  -- `mastery-math`, the software one on `mastery-software` (open-drills-engine-requests §3)
  let own := paths.filter (·.name == (if pkg == .math then "mastery-math" else "mastery-software"))
  -- so is a math-package item of a Mastery lesson (40 to 45): only the math lens takes it, on
  -- `mastery-math` (open-43-engine-requests §4; 41-03-ex4m was refused `ℤ` on mastery-software)
  let mastery := ((lesson.take 2).toString.toNat?).any fun n => 40 ≤ n && n ≤ 45
  let paths := if own.isEmpty || !(lesson == "drills" || (pkg == .math && mastery)) then paths else own
  -- path titles and the learner's own path, for refusals that name where a path differs
  let titles := k.pathNames.map fun n => (n, jStr ((k.pathsJson.getObjValD "paths").getObjValD n) "title")
  let ownPath ← if ← (pathFile c).pathExists then (·.1) <$> loadPathChoice c else pure ""
  return .ok { lesson, paths, cfg, structural, ranges, titles, ownPath,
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

/-- The Mathlib module that defines a course tactic, for the narrow-imports advice. -/
def tacticModule : String → Option String
  | "ring" | "ring_nf" => some "Mathlib.Tactic.Ring"
  | "linarith" | "nlinarith" => some "Mathlib.Tactic.Linarith"
  | "norm_num" => some "Mathlib.Tactic.NormNum"
  | "positivity" => some "Mathlib.Tactic.Positivity"
  | "field_simp" => some "Mathlib.Tactic.FieldSimp"
  | "gcongr" => some "Mathlib.Tactic.GCongr"
  | "interval_cases" => some "Mathlib.Tactic.IntervalCases"
  | "use" => some "Mathlib.Tactic.Use"
  | _ => none

/-- A core Lean name that does the job of a Mathlib name a narrow import leaves out. -/
def coreAlternative : String → Option String
  | "dvd_add" => some "Nat.dvd_add" | "mul_pow" => some "Nat.mul_pow" | "pow_succ" => some "Nat.pow_succ"
  | "add_comm" => some "Nat.add_comm" | "mul_comm" => some "Nat.mul_comm" | "add_mul" => some "Nat.add_mul"
  | "mul_add" => some "Nat.mul_add" | "pow_two" => some "Nat.pow_two"
  | _ => none

/-- A name or tactic Lean does not know in this file but the course introduces: say that the file's
imports leave it out, name them, and a core alternative where there is one (Phase 5: gate 33's
`ring`, gate 36's `mul_pow`, CP3-M's `dvd_add` read as bare "unknown" errors). -/
def importAdvice (pol : Option (Except String Grade.PolicyInput)) (w : WorkerOutput) : Array Finding :=
  match pol with
  | some (.ok inp) =>
    -- a math-package file only: a core file cannot add imports
    if !w.imports.any (·.startsWith "Mathlib") then #[] else
    let imports := ", ".intercalate ((w.imports.filter (· != "Init")).toList.map (s!"`{·}`"))
    let lessonOf := fun (is : Array Intro) => ((is.map (·.lesson)).toList.headD "")
    (w.errors .learner).filterMap fun m => do
      if let some x := unknownIdent? m.text then
        let short := (x.splitOn ".").getLastD x
        let es := inp.constructs.entries.filter fun e => e.constant.any fun k => k == x || k.endsWith ("." ++ x)
        let alt := (coreAlternative short).map (s!"; core Lean has `{·}`, which needs no import") |>.getD ""
        guard (!es.isEmpty || !alt.isEmpty)
        let what := if es.isEmpty then s!"`{x}` comes from Mathlib" else
          s!"`{x}` is a course name ({lessonOf (es.flatMap (·.introducedBy))})"
        return Finding.mk' .builds .fail s!"{what}, but this file's imports do not provide it; its imports are {imports}{alt}"
          (line := some m.range.line)
      guard (m.text == "unknown tactic")
      let line := inp.source[m.range.line - 1]?.getD ""
      -- the word at the error's column (the column can sit inside it or on the spaces before it)
      let isW := fun (ch : Char) => ch.isAlphanum || ch == '_'
      let cs := line.toList
      let start := (cs.take m.range.col).reverse.takeWhile isW |>.length
      let word := String.ofList (((cs.drop (m.range.col - start)).dropWhile (· == ' ')).takeWhile isW)
      let es := inp.tactics.entries.filter (·.id == word)
      guard !es.isEmpty
      let mod := (tacticModule word).map (s!"`{·}`") |>.getD "the Mathlib module that defines it"
      return Finding.mk' .builds .fail
        s!"`{word}` is a course tactic ({lessonOf (es.flatMap (·.introducedBy))}), but this file does not import {mod}; its imports are {imports}"
        (line := some m.range.line)
  | _ => #[]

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

/-- Check 16: the appended checks read as they read after the protected solution (`ref`, the
`hiddenRefModule` output; its appended part starts after line `refEnd`). Lean reads a word with
the newest syntax that parses it, so a learner `elab`, `syntax`, `macro` or `notation` that reuses
a word of the appended checks takes them over: `elab "fail_if_success" t:tacticSeq : tactic =>
pure ()` turned every refusal check of the reflect capstone into a no-op (reflect capstone review).
The appended tactic nodes, then the syntax nodes, are walked in order in both outputs; the first
whose kind the learner's file declares, where the solution's kind is not one its own file
declares, fails. A learner tactic the checks call (`taut`) is declared by both files, under any
name. Statements a learner notation changes are check 16's statement comparison as before. -/
def rereadFindings (w ref : WorkerOutput) (refEnd : Nat) : Array Finding := Id.run do
  let own := fun (x : WorkerOutput) (k : String) => k == "choice" || x.decls.any (·.name == k)
  let pairs : Array (Array (String × String × String) × Array String) := #[
    ((w.tactics.filter (·.part == .appended)).map fun t => (t.kind, t.decl, t.text),
     (ref.tactics.filter (·.range.line > refEnd)).map (·.kind)),
    ((w.syntaxNodes.filter (·.part == .appended)).map fun t => (t.kind, t.decl, ""),
     (ref.syntaxNodes.filter (·.range.line > refEnd)).map (·.kind))]
  for (mine, theirs) in pairs do
    for i in [0:min mine.size theirs.size] do
      let (k, d, text) := mine[i]!
      let r := theirs[i]!
      if own w k && !own ref r then
        let what := if text.isEmpty then "a construct" else s!"`{text}`"
        return #[Finding.mk' .hiddenChecks .fail
          s!"the course's hidden check `{d}` reads differently after your file: {what} is read with syntax your file declares (`{k}`), not as Lean reads it (`{r}`), so the check no longer tests what the course wrote; a tactic, notation or command of yours must not reuse a word of Lean's"
          (decl := if d.isEmpty then none else some d)]
  return #[]

/-- Compile a library variant (`libs`, chapter 42) as module `m` into the workspace's `libs/`
folder, before any learner code runs; its files are pinned like the challenge's. -/
def compileLib (c : Ctx) (ws : Workspace) (pkg : Package) (m : String) (src : FilePath) (learner := false) : IO Pinned := do
  let olean := (m.splitOn ".").foldl (· / ·) (ws.dir / libsDirName) |>.withExtension "olean"
  if let some d := olean.parent then IO.FS.createDirAll d
  let out := ws.dir / libsDirName / s!"{m}.worker.json"
  let a : WorkerArgs := { file := src.toString, out := out.toString, moduleName := some m, olean := some olean.toString,
                          states := false, skipIO := learner }
  let r ← runWorker c pkg a.toArgs maxTimeout #[ws.dir / libsDirName]
  let errs ← if r.exitCode == some 0 then
      pure ((← WorkerOutput.load out).toOption.map (·.errors .learner) |>.getD #[])
    else pure #[]
  unless r.exitCode == some 0 && errs.isEmpty && (← olean.pathExists) do
    let at_ := (errs[0]?.map fun e => s!": line {e.range.line}: {e.text}").getD ""
    throw <| IO.userError (if learner then s!"usage: {relOf c src} must compile on its own as module `{m}` before the files that import it are checked{at_}; run ./prove check on it first"
      else s!"course problem: the library variant {relOf c src} did not compile{at_}")
  return #[(olean, ← IO.FS.readBinFile olean)]

/-- Compile check 16's reference (`hiddenRefModule`) into the workspace before any learner code
runs, and pin its files: the protected solution with the hidden fragment appended, so the clean
process can compare each hidden declaration with what the course wrote. -/
def compileHiddenRef (c : Ctx) (ws : Workspace) (pkg : Package) (cfg : CheckConfig) (text : String)
    (extra : Array FilePath) : IO Pinned := do
  let file := fun (ext : String) => ws.dir / s!"{hiddenRefModule}.{ext}"
  IO.FS.writeFile (file "lean") text
  let a : WorkerArgs := { file := (file "lean").toString, out := (file "worker.json").toString,
                          moduleName := some hiddenRefModule, olean := some (file "olean").toString,
                          heartbeats := cfg.heartbeats, root := some c.layout.root.toString, states := false }
  let r ← runWorker c pkg a.toArgs cfg.timeout extra
  unless r.exitCode == some 0 && (← (file "olean").pathExists) && (← (file "worker.json").pathExists) do
    throw <| IO.userError s!"course problem: the protected solution with its hidden fragment did not compile:\n{capText r.stderr 2000}"
  return #[(file "olean", ← IO.FS.readBinFile (file "olean")), (file "worker.json", ← IO.FS.readBinFile (file "worker.json"))]

/-- `meta = "module"` (§7.8, the `audit-tool` capstone): the item's files as modules
(`Audit/Attr.lean` is `Audit.Attr`), and for one file the item modules it imports, dependencies
first. -/
def itemModules (f : ItemFiles) (files : Array String) (reference : Bool) : Array (String × FilePath) :=
  files.map fun (n : String) => (".".intercalate ((n.dropEnd 5).toString.splitOn "/"), if reference then f.solutionDir / n else f.dir / n)

partial def moduleDeps (all : Array (String × FilePath)) (text : String) (acc : Array (String × FilePath) := #[]) :
    IO (Array (String × FilePath)) := do
  let mut acc := acc
  for l in Text.splitLines text do
    let some m := Text.dropPrefix? (Text.trim l) "import " | continue
    let some (n, p) := all.find? (·.1 == Text.trim m) | continue
    if acc.any (·.1 == n) then continue
    acc ← moduleDeps all (← IO.FS.readFile p) acc
    unless acc.any (·.1 == n) do acc := acc.push (n, p)
  return acc

/-- One pin of a `meta = "module"` fixture: the text of a `/-- … -/ #guard_msgs in` doc comment,
and the lines (1-based, inclusive) of the command it guards. -/
structure FixturePin where
  expected : String
  first : Nat
  last : Nat
  deriving Repr, BEq

/-- A `meta = "module"` fixture with its pins taken out: each `#guard_msgs in` line and the doc
comment just above it are blanked line for line, and the command below, up to the next blank line,
becomes a `FixturePin`. The worker elaborates the blanked text and the engine compares the
messages from outside, so the learner's modules never see the expected reports and have no
`#guard_msgs` to take over (audit-tool capstone review: a learner `elab` on `#guard_msgs` that
did nothing, and a command that copied the pins through the file map, passed every fixture). -/
def stripPins (text : String) : String × Array FixturePin := Id.run do
  let mut ls := Text.splitLines text
  let mut pins := #[]
  for i in [0:ls.size] do
    unless Text.trim ls[i]! == "#guard_msgs in" do continue
    let mut start := i
    if i > 0 && (Text.trim ls[i-1]!).endsWith "-/" then
      let mut j := i - 1
      while j > 0 && !(Text.trim ls[j]!).startsWith "/--" do j := j - 1
      if (Text.trim ls[j]!).startsWith "/--" then start := j
    let doc := Text.trim ("\n".intercalate (ls.extract start i).toList)
    let doc := (Text.dropPrefix? doc "/--").getD doc
    let doc := if doc.endsWith "-/" then (doc.dropEnd 2).toString else doc
    let mut k := i + 1
    while k < ls.size && !Text.isBlank ls[k]! do k := k + 1
    pins := pins.push { expected := Text.trim doc, first := i + 2, last := k }
    for j in [start:i+1] do ls := ls.set! j ""
  return (Text.joinLines ls, pins)

#guard stripPins "x\n/--\ninfo: a\n  b\n-/\n#guard_msgs in\n#audit t\n\ny" ==
  ("x\n\n\n\n\n\n#audit t\n\ny", #[{ expected := "info: a\n  b", first := 7, last := 7 }])
#guard (stripPins "/-- Doc. -/\ntheorem t : True := trivial\n#guard_msgs in\n#audit t").2 ==
  #[{ expected := "", first := 4, last := 4 }]

/-- A message as `#guard_msgs` writes it, and text compared with its whitespace collapsed
(`#guard_msgs (whitespace := lax)`). -/
def pinText (m : WMessage) : String :=
  s!"{if m.severity == "information" then "info" else m.severity}: {m.text}"

def laxText (s : String) : String :=
  " ".intercalate (((s.splitOn "\n").flatMap (·.splitOn " ")).filter (· != ""))

#guard laxText "info: a\n  b\n---\nerror: c " == laxText "info: a b ---\nerror:   c"

/-- The fixtures of a `meta = "module"` item (`solutions/<item>/fixtures/*.lean`, course files that
import the learner's modules): each runs, with its pins taken out (`stripPins`), in its own
worker with initializers enabled, so the learner's attribute and command run. A pinned command
whose messages differ from its pin, or an error or a `sorry` elsewhere, fails check 16 with the
fixture's `-- @lesson`. -/
def moduleFixtures (c : Ctx) (f : ItemFiles) (cfg : CheckConfig) (mods : Array (String × FilePath)) : IO (Array Finding) := do
  let dir := f.solutionDir / "fixtures"
  let names := (← listDir dir).filter (·.endsWith ".lean")
  if names.isEmpty then return #[]
  let ws ← Workspace.create c s!"{f.id}-fixtures"
  try
    for (m, src) in mods do discard <| compileLib c ws f.pkg m src (src.toString.startsWith f.dir.toString)
    let mut fs := #[]
    for n in names do
      let text ← IO.FS.readFile (dir / n)
      let lesson := (Text.splitLines text).findSome? fun l => (Text.dropPrefix? (Text.trim l) "-- @lesson ").map Text.trim
      let (stripped, pins) := stripPins text
      let src := ws.dir / n
      IO.FS.writeFile src stripped
      let out := ws.dir / s!"{n}.worker.json"
      let r ← runWorker c f.pkg ({ file := src.toString, out := out.toString, states := false } : WorkerArgs).toArgs cfg.timeout #[ws.dir / libsDirName]
      let w ← if r.exitCode == some 0 then WorkerOutput.load out else pure (.error "stopped")
      match w with
      | .error _ => fs := fs.push (Finding.mk' .hiddenChecks .fail s!"the course's fixture `{n}` stopped while it ran your modules{if r.timedOut then s!" (after {cfg.timeout} s)" else ""}" (lesson := lesson))
      | .ok w =>
        let pinned := fun (p : FixturePin) (m : WMessage) => p.first ≤ m.range.line && m.range.line ≤ p.last
        let bad := w.messages.filter fun m => !pins.any (pinned · m) && (m.severity == "error" ||
          (m.severity == "warning" && (m.text.startsWith "declaration uses `sorry`" || m.text.startsWith "declaration uses 'sorry'")))
        let mut lines := bad.map fun m => s!"(line {m.range.line}) with your modules: {Grade.oneLine m.text}"
        for p in pins do
          let got := "\n---\n".intercalate ((w.messages.filter (pinned p ·)).map pinText).toList
          unless laxText got == laxText p.expected do
            lines := lines.push s!"(line {p.first}) with your modules printed {if got.isEmpty then "nothing" else Grade.oneLine got}, which is not what the course expects there"
        for l in lines.extract 0 3 do
          fs := fs.push (Finding.mk' .hiddenChecks .fail s!"the course's fixture `{n}` {l}" (lesson := lesson))
    if fs.isEmpty then fs := #[Finding.mk' .hiddenChecks .pass s!"the course's fixtures pass with your modules ({names.size} files)"]
    return fs
  finally ws.remove

/-- §8.3 and §8.5 for one learner file of an item. -/
def checkFile (c : Ctx) (k : Course) (f : ItemFiles) (cfg : CheckConfig) (opts : CheckOpts) (kinds : LeanKinds)
    (lesson : Option String) (learnerPath : FilePath) (mods : Array (String × FilePath) := #[]) : IO ItemResult := do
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
  -- `initialize_in` names the module files whose regions may hold `initialize` (§7.9)
  let initOk := cfg.metaMode == .module && (relativeTo? f.dir learnerPath).any cfg.initializeIn.contains
  let (textFs, starter, eitherStates) := textChecks cfg f learner solution initOk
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
    noTheorem := cfg.locked.isEmpty && cfg.kills.isEmpty && !(cfg.witness matches .names _),
    ai := f.id.kind matches .ai _, observed := {}, met := false, findings := textFs,
    log := relOf c (c.layout.logFile id) }
  -- everything course-controlled that is read after the learner's code runs is read now
  let ranges := policedRanges learner solution
  let pol ← policyFor c k cfg f lesson learner ranges
  let frags ← appendedFragments cfg f
  -- `-- @lesson 10-05|10-01`: the first of the alternatives on the learner's path (Phase 5: gate
  -- 10 pointed math-express learners to 10-05, which that path skips)
  let onPath ← pathSteps c k
  let lessons := (frags.flatMap fragmentLessons).map fun (d, l) => (d, pickLesson onPath l)
  let lessonSpans := (frags.flatMap fragmentLessonSpans).map fun (r, l) => (r, pickLesson onPath l)
  let msgSpans := frags.flatMap fragmentMsgSpans
  -- mutation (check 17): the reference run and the probes, from course text, before learner code
  let plan? ← match cfg.mutation with
    | some m => some <$> planMutation c cfg f m solution frags
    | none => pure none
  let (grader, selfGrader) ← graderExe c
  -- only where the worker binary also grades (not Linux) does its content matter to this run
  let digest ← if selfGrader then pure 0 else fileDigest grader
  let ws ← Workspace.create c id
  try
    let (learnerEnd, challengeText, gradedText_) ← writeWorkspace ws cfg f learner solution plan? starter
    -- check 19's library variant, or a `meta = "module"` item's own modules, compiled first
    let libPinned ← mods.foldlM (fun acc (m, src) => return acc ++ (← compileLib c ws f.pkg m src (!opts.reference && src.toString.startsWith f.dir.toString))) #[]
    let extra := if mods.isEmpty then #[] else #[ws.dir / libsDirName]
    -- what those modules declare is supplied text for check 12, not a library constant
    let localNames ← mods.foldlM (fun acc (m, _) => do
      match ← WorkerOutput.load (ws.dir / libsDirName / s!"{m}.worker.json") with
      | .ok w => pure (acc ++ w.decls.map (·.name))
      | .error _ => pure acc) #[]
    let pol := pol.map (·.map fun inp => { inp with localNames })
    -- check 16's reference, when the learner's text can change how the hidden fragment reads (a
    -- `meta` item, a macro, notation, instance, `open`, …); never for `meta = "module"`, whose
    -- solution imports the learner's modules
    let (refText, refEnd) := gradedText solution frags
    let refPinned ← if cfg.hidden.isSome && !opts.reference && cfg.metaMode != .module &&
        (cfg.metaMode != .none || readsFragment learner ranges) then
        compileHiddenRef c ws f.pkg cfg refText extra
      else pure #[]
    let (rc, rg, pinned) ← elaborate c ws cfg f learnerEnd extra
    let pinned := pinned ++ libPinned ++ refPinned
    let logs := #["== challenge worker", rc.stderr, "== graded worker", rg.stderr]
    if rc.exitCode != some 0 then
      throw <| IO.userError s!"course problem: the challenge of {id} did not elaborate:\n{capText rc.stderr 4000}"
    let finish : ItemResult → Array String → IO ItemResult := fun r more => do
      -- an axiom line that blames a refused tactic follows the policy lines it points back to
      let rank := fun (f : Finding) => if f.check == .axioms && f.message.startsWith "`" &&
          (f.message.splitOn "(not available yet, see above)").length > 1 then 2 * CheckId.policy.number + 1
        else 2 * f.check.number
      -- a syntax lint inside a `-- @shipped` region is the teammate's or the assistant's content,
      -- which the item ships on purpose: a policy failure there, not a frame failure (open-11-gate §3)
      let shipped := ((Gap.scan learner).toOption.map fun sc => (sc.regions.filter (·.shipped)).map fun g => (g.openLine, g.closeLine)).getD #[]
      let frame := fun (f : Finding) => frameFailure f &&
        !(f.check == .syntaxLints && f.line.any fun l => shipped.any fun (a, b) => a < l && l < b)
      let r := { r with met := r.target.satisfiedBy r.observed && !(r.starter && r.findings.any frame),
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
          (mods.map (·.1)) (!refPinned.isEmpty) msgSpans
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
      | some scan => Grade.lintNodes cfg f.id.isGate scan graded textFs initOk
      | none => #[]
    -- `simp_args = "all-used"`: each argument the linter reports as unused fails (§5.1 of
    -- open-10-engine-requests)
    let simpFs := if !cfg.simpArgsAllUsed then #[] else
      ((graded.messages.filter fun m => m.part == .learner && linterName? m.text == some "unusedSimpArgs").map fun m =>
        Finding.mk' .policy .fail s!"this exercise asks for `simp` with only the arguments it uses: {(m.text.splitOn "\n").headD ""}" (line := some m.range.line))
    -- a deprecation warning in the learner's lines, under `warnings = "deny-deprecated"`
    let simpFs := simpFs ++ if !cfg.denyDeprecated then #[] else
      (graded.messages.filter fun m => m.part == .learner && m.severity == "warning" && (m.text.splitOn "deprecated").length > 1).map fun m =>
        Finding.mk' .policy .fail s!"this exercise asks for current names, with no deprecation warning: {(m.text.splitOn "\n").headD ""}" (line := some m.range.line)
    -- `names_used` and `constructs_deny_types` read the live constants the clean process reported
    let pol := pol.map (·.map fun inp => { inp with uses := (report.map (·.uses)).getD #[] })
    let cliFs := nodeFs ++ cliChecks pol graded ++ simpFs ++ importAdvice pol graded
    let rows := (report.map (·.axioms)).getD #[]
    -- in starter state the hidden suite's theorems are not the learner's: their axioms never enter
    -- the shipped `expect`, which would show hidden names (open-44-gate-requests §5)
    let rows := if starter then rows.filter fun r => !graded.appendedDecls.any (nameMatches r.decl ·.name) else rows
    let axs := rows.foldl (fun acc r => acc ++ r.axioms.filter (!acc.contains ·)) #[]
    -- each theorem against its own allow-list (`axioms_by_name`)
    let extra := rows.foldl (fun acc r => acc ++ r.axioms.filter fun a =>
      a != "sorryAx" && !axiomAllowed (cfg.allowedAxiomsFor r.decl) r.decl a && !acc.contains a) #[]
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
    let shadowFs := if moved then #[] else (shadowFindings graded challengeNames (Text.splitLines gradedText_)).filter
      fun f => !cfg.helpersChecked.any fun h => f.decl.any (nameMatches h ·)
    let cleanFs := if shadowFs.isEmpty then cleanFs else
      shadowFs ++ cleanFs.filter fun f => !((f.check == .hiddenChecks || f.check == .witnesses) && f.status == .fail)
    -- the appended checks must parse as they do after the course's solution (reflect capstone
    -- review: an `elab "fail_if_success"` emptied every refusal check of the hidden suite)
    let cleanFs ← if refPinned.isEmpty then pure cleanFs else
      match ← WorkerOutput.load (ws.dir / s!"{hiddenRefModule}.worker.json") with
      | .ok ref => pure (rereadFindings graded ref refEnd ++ cleanFs)
      | .error _ => pure cleanFs
    -- `Classical.choice` that only an `omega` brings in (it does on a goal with `∧`): name that
    -- cause, not the generic `by_cases` list (open-CP1-engine-requests §7)
    let cleanFs := cleanFs.map fun f =>
      let classical := (f.message.splitOn "classical reasoning (axiom `Classical.choice`)").length > 1
      let d := f.decl.getD ""
      let ts := graded.tactics.filter fun t => t.part == .learner && (nameMatches d t.decl || nameMatches t.decl d)
      let usesOmega := ts.any (·.kind == "Lean.Parser.Tactic.omega")
      let other := ts.any (fun t => ["by_cases", "by_contra", "Classical"].any fun w => (t.text.splitOn w).length > 1) ||
        graded.constants.any fun k => k.part == .learner && nameMatches d k.decl && k.name.startsWith "Classical."
      -- a learner `Classical.choose`/`Classical.epsilon` is named as the cause (open-41-engine-requests §7)
      let chooser := graded.constants.find? fun k => k.part == .learner && nameMatches d k.decl &&
        ["Classical.choose", "Classical.epsilon", "Classical.indefiniteDescription", "Classical.choice"].contains k.name
      -- reached through a declaration of the file (the grader names it): the step in that
      -- declaration that brings it in, with its line (Phase 5)
      let via := ((f.message.splitOn "` uses `").getD 1 "").splitOn "`" |>.headD ""
      let viaTs := graded.tactics.filter fun t => t.part == .learner && !via.isEmpty &&
        (t.decl == via || t.decl.endsWith ("." ++ via))
      let viaStep := viaTs.find? fun t => t.kind == "Lean.Parser.Tactic.omega" ||
        ["by_cases", "by_contra", "Classical"].any fun w => (t.text.splitOn w).length > 1
      if classical && (f.message.splitOn "whose proof brings in classical reasoning").length > 1 then
        match viaStep with
        | some t =>
          let word := ((t.text.splitOn " ").headD t.text)
          let why := if t.kind == "Lean.Parser.Tactic.omega" then
              "`omega` uses it when the goal is not plain arithmetic: split the goal first, or write `exfalso` before `omega`"
            else s!"`{word}` on a proposition with no decision procedure uses it: case on the hypotheses you have instead"
          { f with message := s!"{f.message}; in `{via}` it comes from `{word}` (line {t.range.line}): {why}" }
        | none => f
      else if classical && usesOmega && !other then
        { f with message := s!"{(f.message.splitOn "the proof uses classical").headD ""}the proof uses classical reasoning (axiom `Classical.choice`), which this exercise does not allow, and here it comes from `omega`, which uses it when the goal is not plain arithmetic (an `∧`, or a goal that is no comparison of numbers): split the goal first (`constructor`, or `⟨by omega, by omega⟩`), or write `exfalso` before `omega` when the hypotheses contradict each other" }
      else if classical && chooser.isSome then
        { f with message := s!"{(f.message.splitOn "the proof uses classical").headD ""}the proof uses classical reasoning (axiom `Classical.choice`), which this exercise does not allow, and here it comes from `{(chooser.map (·.name)).getD ""}`, which picks a value without building it: define the value from the data instead" }
      -- a hidden check that reads a statement the learner wrote in `helpers` (`helpers_checked`):
      -- the statement may be what falls short, not a definition (open-41-engine-requests §8)
      else if f.check == .hiddenChecks && !cfg.helpersChecked.isEmpty &&
          f.message.endsWith "Your definitions do not yet behave as the exercise requires" then
        let named := cfg.helpersChecked.filter fun h => (f.message.splitOn (h.splitOn ".").getLast!).length > 1
        let hs := if named.isEmpty then cfg.helpersChecked else named
        { f with message := (f.message.dropSuffix "Your definitions do not yet behave as the exercise requires").toString ++
            s!"Your statement of {", ".intercalate (hs.toList.map (s!"`{·}`"))} (or a definition it uses) does not yet say what the exercise asks" }
      else f
    let (findings, progress) :=
      refineFindings scan? graded (Text.splitLines learner) starter (textFs ++ cleanFs ++ cliFs ++ anonFs ++ spaceFs)
        (shippedPass := cfg.expect == .pass) (exempt := exemptRegions)
        (errorGoal := !starter && (cfg.goal.getD cfg.expect) matches .error ..)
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
    finish { base with findings, axioms := axs.filter (· != "sorryAx"), errors := shown,
                       primary := primaryError kinds (graded.errors .learner), progress, observed := obs,
                       peakKb := ((report.map (·.peakKb)).getD 0, graded.peakKb) }
      #["== grader", rr.stderr, s!"peak memory: grader {((report.map (·.peakKb)).getD 0) / 1024} MB, graded worker {graded.peakKb / 1024} MB"]
  finally
    unless opts.keep do ws.remove

/-- Check 19 (`libs`, chapter 42): the file against each library variant
(`solutions/<item>/libs/<variant>.lean`, compiled as the module named by the variant without its
last component: `Lib.v2` is `Lib`), each in its own workspace. The first variant that fails gives
the result, its failures named with the variant; a file in its starter state is checked once. -/
def checkFileLibs (c : Ctx) (k : Course) (f : ItemFiles) (cfg : CheckConfig) (opts : CheckOpts) (kinds : LeanKinds)
    (lesson : Option String) (path : FilePath) : IO ItemResult := do
  if cfg.libs.isEmpty then return ← checkFile c k f cfg opts kinds lesson path
  let mut rs := #[]
  for v in cfg.libs do
    let src := f.solutionDir / libsDirName / s!"{v}.lean"
    unless ← src.pathExists do throw <| IO.userError s!"course problem: missing library variant {relOf c src}"
    let r ← checkFile c k f cfg opts kinds lesson path #[(".".intercalate ((v.splitOn ".").dropLast), src)]
    rs := rs.push (v, r)
    if r.starter then break
  let names := ", ".intercalate (cfg.libs.toList.map (s!"`{·}`"))
  let (_, r0) := rs[0]!
  match rs.find? (!·.2.met) with
  | none => return { r0 with findings := r0.findings.push (Finding.mk' .libraryVariants .pass s!"passes against every library variant ({names})") }
  | some (v, r) =>
    let tag := fun (x : Finding) => if x.status == .fail then { x with message := s!"with library `{v}`: {x.message}" } else x
    -- a passing variant's deprecation warnings name the replacement: shown, labelled with it
    -- (open-42-engine-requests §9 (d), §12 (a))
    let warns := (rs.filter (·.2.met)).flatMap fun (v', r') =>
      (r'.errors.filter fun m => m.severity == "warning" && (m.text.splitOn "deprecated").length > 1).map fun m =>
        Finding.mk' .libraryVariants .advice s!"with library `{v'}` (which your file passes): {(m.text.splitOn "\n").headD ""}" (line := some m.range.line)
    -- the advice about what changes between variants only when their verdicts differ (§11 (a), §12 (d))
    let msg := if cfg.libs.size == 1 then s!"your file does not pass against the library variant `{v}`"
      else if rs.all (!·.2.met) then s!"your file does not pass against any library variant ({names})"
      else s!"your file does not pass against the library variant `{v}`; it must pass against every variant ({names}), so do not rely on what changes between them (a `simp` lemma, a lemma's name)"
    return { r with findings := (r.findings.map tag) ++ warns |>.push (Finding.mk' .libraryVariants .fail msg) }

/-- The learner files of an item: the `.lean` files of its solution mirror, the hidden fragment
excluded. -/
def expectedFiles (cfg : CheckConfig) (f : ItemFiles) : IO (Array String) := do
  let top := (← listDir f.solutionDir).filter fun n =>
    n.endsWith ".lean" && !n.startsWith "." && cfg.hidden != some n
  if cfg.metaMode != .module then return top
  -- `meta = "module"`: the files of module folders too (`Audit/Attr.lean`), never `fixtures/`
  let mut out := top
  for d in ← listDir f.solutionDir do
    if d.startsWith "." || ["fixtures", "libs", "vacuity"].contains d || !(← (f.solutionDir / d).isDir) then continue
    out := out ++ ((← listDir (f.solutionDir / d)).filter (·.endsWith ".lean")).map fun n => d ++ "/" ++ n
  return out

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
  -- a part of a checkpoint, drill or capstone follows its set's step on the paths; else the
  -- README's `lesson:` wins (an AI item practises one lesson, a rep drills one lesson's skill:
  -- open-drills-engine-requests §1), else the ID's, else the chapter's last lesson
  let readme ← readmeLesson f
  let lesson := if f.id.isPart && !f.id.isRep then some (setStep k (setRelOf f.relDir)) else
    readme.filter (fun l => (k.lesson? l).isSome) |>.orElse fun _ => itemLesson k f.id
  let present := f.leanFiles.map (·.fileName.getD "")
  let extra := present.filter (!expected.contains ·)
  let mut rs := #[]
  let mods := if cfg.metaMode == .module then itemModules f expected opts.reference else #[]
  for n in expected do
    if present.contains n || opts.reference || (cfg.metaMode == .module && (← (f.dir / n).pathExists)) then
      if cfg.metaMode == .module then
        let deps ← moduleDeps mods (← IO.FS.readFile (if opts.reference then f.solutionDir / n else f.dir / n))
        rs := rs.push (← checkFile c k f cfg opts kinds lesson (f.dir / n) deps)
      else rs := rs.push (← checkFileLibs c k f cfg opts kinds lesson (f.dir / n))
    else
      let renamed := extra.find? (·.toLower == n.toLower)
      let why := match renamed with
        | some r => s!"{n} is missing from {f.relDir}; you renamed it to {r}: rename it back to {n}"
        | none => s!"{n} is missing from {f.relDir}; restore it from the course (for example `git checkout -- {f.relDir}/{n}`)"
      rs := rs.push (unreadResult f cfg lesson s!"{f.relDir}/{n}" why "the file is missing")
  -- the audit verdicts (§5.1 kind 8), graded with the item's other files
  if hasAudit then
    rs := rs.push (← gradeAudit c f lesson (f.dir / auditFile) audit s!"{f.relDir}/{auditFile}" opts.reference)
  if hasAnswers then
    rs := rs.push (← gradeAnswers c f lesson (f.dir / answersFile) answers s!"{f.relDir}/{answersFile}" opts.reference)
  let notes := extra.map (fun n =>
    Finding.mk' .overlay .advice s!"{n} is not part of {f.id}, so it was not checked; move it out of {f.relDir} if it is a scratch file") ++
    f.copies.map fun d =>
      Finding.mk' .overlay .advice s!"{d} looks like a copy of {f.id}'s folder; it was not checked (the course's folder {f.relDir} was). {copyWayForward f.id.toString}"
  if let some r0 := rs[0]? then rs := rs.set! 0 { r0 with findings := r0.findings ++ notes }
  -- `meta = "module"`: once no file is in its starter state, the fixtures run on the modules
  if cfg.metaMode == .module && !rs.isEmpty && !rs.any (·.starter) then
    let fx ← moduleFixtures c f cfg mods
    let last := rs.size - 1
    let r := rs[last]!
    let failed := fx.any (·.status == .fail)
    let obs := if failed then { r.observed with failedChecks := r.observed.failedChecks.push "hidden-checks: a fixture failed" } else r.observed
    rs := rs.set! last { r with findings := r.findings ++ fx, met := r.met && !failed, observed := obs }
  if rs.size > 1 && rs.any (!·.starter) then
    return rs.map fun r => if r.starter then { r with met := false, waiting := r.met } else r
  return rs

/-! ## Plain files (demos, examples, scratch) -/

/-- What a check of a file on its own does not do for the §7.9 constructs that switch checks off or
trust compiled code, said as advice with the line (open-12-requests §9,
open-00-kernel-bypass-free-file request 1): an import outside `Init` and `Std` (`import Lean` can
run code that turns the kernel check off), a `debug.*` option, `maxHeartbeats 0`, `native_decide`
and `decide +native`. -/
def freeFileAdvice (text : String) (pkg : Package := .core) (imports : Option (Array String) := none) :
    Array Finding := Id.run do
  let ls := Text.splitLines (Text.blankCommentsAndStrings text)
  -- a sidecar's `imports` names what the file may import: no advice for those (open-44-requests §4)
  let roots := imports.getD pkg.defaultImports
  let mut out := #[]
  for h : i in [0:ls.size] do
    let t := Text.trim ls[i]
    let say := fun (what why : String) => Finding.mk' .syntaxLints .advice
      s!"banned construct in graded work: {what}; {why}" (line := some (i + 1))
    if let some m := Text.dropPrefix? t "import " then
      unless roots.any fun r => m == r || m.startsWith (r ++ ".") do
        out := out.push (say s!"`import {m}`" s!"a file that imports more than {" and ".intercalate (roots.toList.map (s!"`{·}`"))} can run code of its own while Lean reads it, and a check of the file on its own does not re-check its proofs in a clean process")
    if (t.splitOn "set_option debug.").length > 1 then
      out := out.push (say "a `debug.*` option" "it can switch a check off for a declaration, which nothing in this output shows")
    if (t.splitOn "maxHeartbeats 0").length > 1 then
      out := out.push (say "`set_option maxHeartbeats 0`" "it removes the time limit that stops a looping proof")
    if (t.splitOn "native_decide").length > 1 || (t.splitOn "decide +native").length > 1 then
      out := out.push (say "`native_decide`" "it trusts compiled code; `./prove axioms` names its axiom")
  return out

#guard (freeFileAdvice "import Lean
set_option maxHeartbeats 0 in
theorem t : True := by native_decide
-- native_decide in a comment
").size == 3

/-- Advice for each theorem hypothesis Lean's linter reports unused in a file outside an item (Phase
5: the evidence command of an audit ended "goal met: pass" with the only signal two lines up). A
warning counts when it sits on a theorem's statement, before its `:=`. -/
def unusedHypAdvice (w : WorkerOutput) (text : String) : Array Finding :=
  let ls := Text.splitLines text
  let headerOf := fun (d : WDecl) => d.range.map fun r =>
    let stop := ((List.range (ls.size + 1)).find? fun i => i ≥ r.line && (ls[i - 1]?.getD "").contains ':' &&
      ((ls[i - 1]?.getD "").splitOn ":=").length > 1).getD r.line
    (r.line, stop)
  let heads := (w.learnerDecls.filter (·.kind == "theorem")).filterMap fun d => (headerOf d).map (d.name, ·)
  (w.learnerMessages.filter fun m => m.severity == "warning" && linterName? m.text == some "unusedVariables").filterMap fun m => do
    let (d, _) ← heads.find? fun (_, a, b) => a ≤ m.range.line && m.range.line ≤ b
    let x := (((m.text.splitOn "`").getD 1 "").splitOn "`").headD ""
    guard !x.isEmpty
    return Finding.mk' .hypothesesUsed .advice
      s!"hypothesis `{x}` of `{(d.splitOn ".").getLastD d}` is never used: check that the hypotheses can all hold together (12-02)"
      (line := some m.range.line)

/-- Elaborate a file that is not part of an item and compare it with its sidecar
`<Stem>.check.toml` (`expect`), or with `pass` when there is none. -/
def checkPlainFile (c : Ctx) (path : FilePath) (states : Bool := false) (pkg? : Option Package := none)
    (untrusted : Bool := false) : IO (ItemResult × WorkerOutput) := do
  let rel := relOf c path
  let pkg := pkg?.getD (if rel.startsWith "math/" then Package.math else .core)
  -- a fixture (AGENTS.md's untrusted folders) never runs `IO` while it is elaborated
  let untrusted := untrusted || (rel.splitOn "/").any (["ai", "audit", "output", "asked", "impl"].contains ·)
  let side := path.withExtension "check.toml"
  let cfg ← if ← side.pathExists then loadHeader side else pure { expect := .pass }
  let kinds ← loadKinds c
  let id := (factKeyOf? rel).getD rel
  let ws ← Workspace.create c ((path.fileStem.getD "file"))
  try
    let a : WorkerArgs := {
      file := path.toString, out := (ws.dir / "file.worker.json").toString, moduleName := path.fileStem,
      heartbeats := cfg.heartbeats, root := some c.layout.root.toString, states, skipIO := untrusted }
    let r ← runWorker c pkg a.toArgs cfg.timeout
    let w ← if r.timedOut then pure default else liftExceptStr "worker" (← WorkerOutput.load (ws.dir / "file.worker.json"))
    let axs := (w.learnerDecls.foldl (fun acc d => acc ++ d.axioms.filter (!acc.contains ·)) #[])
    let extra := w.learnerDecls.foldl (fun acc d => acc ++ d.axioms.filter fun a =>
      a != "sorryAx" && !axiomAllowed (cfg.allowedAxiomsFor d.name) d.name a && !acc.contains a) #[]
    let obs : Observed := if r.timedOut then { timedOut := true } else observe kinds w #[] false extra
    -- an `example` that holds `sorry` counts toward the verdict, so a file whose only open goals
    -- are examples can declare `expect = "sorry"` (open-33-01-split-mastery §2)
    let obs := if r.timedOut then obs else
      { obs with sorryDecls := obs.sorryDecls ++ ((anonymousSorries w).map (·.2)).filter (!obs.sorryDecls.contains ·) }
    let text ← IO.FS.readFile path
    let res : ItemResult := {
      id, file := rel, starter := false, target := cfg.expect, observed := obs,
      met := cfg.expect.satisfiedBy obs, findings := freeFileAdvice text pkg cfg.imports ++ unusedHypAdvice w text,
      axioms := axs.filter (· != "sorryAx"),
      errors := w.learnerMessages, log := "", noTheorem := !w.learnerDecls.any (·.kind == "theorem"),
      showInfo := rel.startsWith "my-proofs/" || rel.startsWith "math/my-proofs/" }
    return (res, w)
  finally
    ws.remove

/-! ## Targets -/

/-- The rest of a part's ID from its folder below the set folder: `spec`, `spec-twin`, `st1`
(`states/1-…`). -/
def partPath? : List String → Option String
  | ["states", d] => some s!"st{(d.splitOn "-").headD ""}"
  | [d, "twin"] => some s!"{d}-twin"
  | [d] => some d
  | _ => none

/-- The item ID of an item folder, from its path relative to the course root. -/
def itemIdOfRel? (rel : String) : Option String := do
  let cs := (rel.splitOn "/").filter (· != "")
  let cs := if cs.headD "" == "math" then cs.drop 1 else cs
  match cs with
  | "checkpoints" :: set :: sub => return s!"{(set.splitOn "-").headD ""}-{← partPath? sub}"
  | "capstones" :: name :: sub => return s!"capstone-{name}-{← partPath? sub}"
  | "drills" :: "mastery" :: d :: sub => return s!"{d}-{← partPath? sub}"
  | ["drills", "reps", d] => return s!"rep-{(d.splitOn "-").headD ""}"
  | _ => pure ()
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
#guard itemIdOfRel? "checkpoints/CP1-after-07/spec/twin" == some "CP1-spec-twin"
#guard itemIdOfRel? "checkpoints/CP2-after-12/states/1-the-counter" == some "CP2-st1"
#guard itemIdOfRel? "capstones/essentials/audit" == some "capstone-essentials-audit"
#guard itemIdOfRel? "capstones/essentials/audit/contract" == none
#guard itemIdOfRel? "drills/reps/04-calc-chains" == some "rep-04" && itemIdOfRel? "math/drills/reps/13-finset-sums" == some "rep-13"
#guard itemIdOfRel? "drills/mastery/D1/math/twin" == some "D1-math-twin" && itemIdOfRel? "drills/reps/04-calc-chains/x" == none
#guard setRelOf "capstones/essentials/audit" == "capstones/essentials" && setRelOf "drills/mastery/D1/math/twin" == "drills/mastery/D1"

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

/-- The `.lean` files under `dir` that have a `<Stem>.check.toml` sidecar (symbolic links not followed). -/
partial def sidecarFiles (dir : FilePath) : IO (Array FilePath) := do
  let mut out := #[]
  for n in ← listDir dir do
    let p := dir / n
    if n.startsWith "." || (← p.symlinkMetadata).type == .symlink then continue
    if ← p.isDir then out := out ++ (← sidecarFiles p)
    else if n.endsWith ".lean" && (← (p.withExtension "check.toml").pathExists) then out := out.push p
  return out

/-- Every item folder (holding `check.toml`) and plain `.lean` file under `dir`. Symbolic links
are not followed, and a folder holding `check.toml` that is not an item folder of the course (a
copied `exercises-original/…`) is skipped with advice instead of stopping the whole check
(red-team round 2). -/
partial def jobsUnder (c : Ctx) (dir : FilePath) (fixtures : Bool := false) : IO (Array Job) := do
  let rel := relOf c dir
  if ← (dir / "check.toml").pathExists then
    -- an item folder is graded as its item or not at all, never file by file
    let some id := itemIdOfRel? rel >>= ItemId.parse?
      | let cs := (rel.splitOn "/").filter (· != "")
        let cs := if cs.headD "" == "math" then cs.drop 1 else cs
        let ch := (String.ofList ((cs.getD 1 "").toList.take 2)).toNat?
        let like := (copyOf? ch ((rel.splitOn "/").getLastD "")).map (s!" of {·}") |>.getD " of an item folder"
        return #[.skipped s!"{rel} looks like a copy{like}; it was not checked. {copyWayForward ((copyOf? ch ((rel.splitOn "/").getLastD "")).getD "<ID>")}"]
    let item ← match ← resolveItem c.layout id with
      | .ok f => pure (if f.dir.normalize == dir.normalize then #[Job.item f]
          else #[.skipped s!"{rel} looks like a copy of {id}; it was not checked (the course's folder {f.relDir} was). {copyWayForward id.toString}"])
      | .error _ => pure #[]
    let twin ← if ← (dir / "twin").isDir then jobsUnder c (dir / "twin") fixtures else pure #[]
    -- `check --all` and `dev facts` also run the fixtures inside an item folder (an AI item's
    -- `output/`, a gate's `audit/` packages and `asked/` contracts) that carry a sidecar, as plain
    -- files with their `IO` skipped; the item itself is still graded as a whole
    -- (open-45-02-ai-item-output-facts, open-45-gate-requests §1)
    let mut fx := #[]
    if fixtures then
      for n in ← listDir dir do
        if n == "twin" || n.startsWith "." || !(← (dir / n).isDir) then continue
        fx := fx ++ (← sidecarFiles (dir / n)).map Job.file
    return item ++ twin ++ fx
  let mut out := #[]
  for n in ← listDir dir do
    let p := dir / n
    if n == "solutions" || n.startsWith "." then continue
    if (← p.symlinkMetadata).type == .symlink then continue
    if ← p.isDir then out := out ++ (← jobsUnder c p fixtures)
    else if n.endsWith ".lean" then out := out.push (.file p)
  return out

/-- The set folders of the course: every checkpoint, capstone and mastery drill folder, and the
`drills/reps` folder of each package (not a set: its reps are items, graded one by one, but they
are listed, checked and linted wherever the sets are). -/
def setFolders (c : Ctx) : IO (Array FilePath) := do
  let mut out := #[]
  for p in [Package.core, .math] do
    for sub in [["checkpoints"], ["capstones"], ["drills", "mastery"]] do
      let base := sub.foldl (· / ·) (c.layout.pkgRoot p)
      for n in ← listDir base do
        if !n.startsWith "." && (← (base / n).isDir) then out := out.push (base / n)
    let reps := c.layout.pkgRoot p / "drills" / "reps"
    if ← reps.isDir then out := out.push reps
  return out

/-- The jobs of a set folder: every part (item folder) and, for a checkpoint, its plain files (the
teammates' attempts under `states/`, with sidecars); a capstone's or drill's other files
(`templates/`, `impl/`) are not graded. `twin`: `some false` leaves out each `-twin` part, `some
true` grades each twin in place of its primary, `none` keeps both. -/
def setJobs (c : Ctx) (dir : FilePath) (twin : Option Bool) : IO (Array Job) := do
  let checkpoint := ((relOf c dir).splitOn "/").contains "checkpoints"
  let js ← jobsUnder c dir
  let ids := js.filterMap fun | .item f => some (toString f.id) | _ => none
  return js.filter fun
    | .item f =>
      let s := toString f.id
      match twin with
      | some true => !ids.contains (s ++ "-twin")
      | some false => !s.endsWith "-twin"
      | none => true
    | .file _ => checkpoint
    | .skipped _ => true

/-- The parts of a set that its protected solution mirror holds: each folder with a graded file
(a `.lean` file without a `<stem>.check.toml` sidecar, an answers or a verdicts file), `st<k>` for
`states/<k>-…`. A part whose folder is gone from the learner's copy (deleted, renamed, its
`check.toml` lost) is then missing from the set, never left out of its rule (regression red team:
`CP1` passed with its `review/` folder deleted). -/
def mirrorParts (c : Ctx) (dir : FilePath) : IO (Array String) := do
  let some sol := solutionRelPath? (relOf c dir) | return #[]
  let graded := fun (d : FilePath) => do
    let fs ← listDir d
    return fs.any (fun x => x == answersFile || x == auditFile) ||
      fs.any fun x => x.endsWith ".lean" && !fs.contains ((x.dropEnd 5).toString ++ ".check.toml")
  let base := c.layout.root / sol
  let mut out := #[]
  for n in ← listDir base do
    if n.startsWith "." || !(← (base / n).isDir) then continue
    if n == "states" then
      for k in ← listDir (base / n) do
        if (← (base / n / k).isDir) && (← graded (base / n / k)) then out := out.push s!"st{(k.splitOn "-").headD k}"
    else if ← graded (base / n) then out := out.push n
  return out

/-- Every item of the course: its ID and its learner files' stems (for "did you mean"). -/
def allItems (c : Ctx) : IO (Array (String × Array String)) := do
  let mut out := #[]
  let mut js := #[]
  for p in [Package.core, .math] do
    if ← (c.layout.chaptersDir p).isDir then js := js ++ (← jobsUnder c (c.layout.chaptersDir p))
  for d in ← setFolders c do js := js ++ (← jobsUnder c d)
  for j in js do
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
  | some (.set sc) => throw <| IO.userError s!"usage: {sc} is a whole checkpoint or drill; run ./prove check {target} from the course root"
  | some (.chapter nn) =>
    let ds ← chapterDirs c.layout nn
    if ds.isEmpty then throw <| IO.userError s!"usage: no chapter folder for {target}"
    -- a chapter's math-package folder (40 to 45) holds its Mathlib items and demos as well
    return (← ds.foldlM (fun acc d => return acc ++ (← jobsUnder c d)) #[]).filter fun | .file _ => false | _ => true
  | some (.lesson nn ll) =>
    let ds ← chapterDirs c.layout nn
    if ds.isEmpty then throw <| IO.userError s!"usage: no chapter folder for {target}"
    ds.foldlM (fun acc d => do
      let names := (← listDir (d / "exercises")).filter (·.startsWith (pad2 ll ++ "-"))
      names.foldlM (fun acc (n : String) => return acc ++ (← jobsUnder c (d / "exercises" / n))) acc) #[]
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

/-- Run `f` over `xs` with at most `jobs` at a time, keeping order. Each of `jobs` threads takes
the next element as soon as it is free (the earlier fixed batches of `jobs` waited for the slowest
of each batch, which left most of a 4-core CI runner idle behind one long item). -/
def parMap {α β : Type} (jobs : Nat) (xs : Array α) (f : α → IO β) : IO (Array (Except IO.Error β)) := do
  let next ← IO.mkRef 0
  let slots ← IO.mkRef (Array.replicate xs.size (none : Option (Except IO.Error β)))
  let lane : IO Unit := do
    repeat
      let i ← next.modifyGet fun i => (i, i + 1)
      let some x := xs[i]? | break
      let r ← (f x).toBaseIO
      slots.modify (·.set! i (some r))
  let ts ← (List.range (min (max jobs 1) xs.size)).mapM fun _ => IO.asTask lane .dedicated
  for t in ts do
    if let .error e ← IO.wait t then throw e
  return (← slots.get).map (·.getD (.error (IO.userError "parMap: an element was not run")))

/-- The item a single `.lean` file outside every item folder is a copy of: a learner file of an item
folder with the same file name, or else with the same first `namespace`. `some none` when the file
has GAP regions but no item matches; `none` when it has no GAP region (or a sidecar, or is a
solution). -/
partial def copiedItem? (c : Ctx) (p : FilePath) : IO (Option (Option String)) := do
  let rel := relOf c p
  if (rel.splitOn "/").contains "solutions" || (← (p.withExtension "check.toml").pathExists) then return none
  let text ← IO.FS.readFile p
  let some sc := (Gap.scan text).toOption | return none
  if sc.regions.isEmpty then return none
  let nsOf := fun (t : String) => (Text.splitLines t).findSome? fun l =>
    match Grade.codeTokens l |>.toList with
    | "namespace" :: n :: _ => some n
    | _ => none
  let ns := nsOf text
  let name := p.fileName.getD ""
  let mut byName : Array String := #[]
  let mut byNs : Array String := #[]
  let rec walk (d : FilePath) (acc : Array FilePath) : IO (Array FilePath) := do
    let mut acc := acc
    for n in ← listDir d do
      if n.startsWith "." || n == "solutions" then continue
      let q := d / n
      if ← q.isDir then acc ← walk q acc
      else if n.endsWith ".lean" && (← (d / "check.toml").pathExists) then acc := acc.push q
    return acc
  let mut files := #[]
  for top in ["chapters", "checkpoints", "capstones", "drills", "math/chapters", "math/checkpoints", "math/drills"] do
    if ← (c.layout.root / top).isDir then files ← walk (c.layout.root / top) files
  for q in files do
    if q.normalize == p.normalize then continue
    let some id := (q.parent.map (relOf c ·)) >>= itemIdOfRel? | continue
    let sameNs := ns.isSome && nsOf (← IO.FS.readFile q) == ns
    if q.fileName == some name && (ns.isNone || sameNs) then byName := byName.push id
    else if sameNs then byNs := byNs.push id
  return some ((byName ++ byNs)[0]?)

/-- A single file with GAP regions outside its item folder is never "goal met": the item's hidden
checks, statement lock and policy did not run on it (Phase 5: a copy of 00-01-ex1 with a wrong
answer printed "goal met: pass"). -/
def markCopy (c : Ctx) (p : FilePath) (r : ItemResult) : IO ItemResult := do
  -- a module file below its own item folder (`capstones/audit-tool/tool/Audit/Attr.lean`) is
  -- part of that item, not a copy
  if (← (p.withExtension "check.toml").pathExists) || ((relOf c p).splitOn "/").contains "solutions" then return r
  let rec owner (d : FilePath) : Nat → IO (Option String)
    | 0 => return none
    | n + 1 => do
      if d.normalize == c.layout.root.normalize then return none
      if ← (d / "check.toml").pathExists then return itemIdOfRel? (relOf c d)
      match d.parent with
      | some q => owner q n
      | none => return none
  if (← copiedItem? c p).isSome then
    if let some id ← owner ((p.parent.getD ".").parent.getD ".") 8 then
      return { r with met := false, note := some s!"not graded on its own: this file is part of {id}; run ./prove check {id}" }
  let some id? ← copiedItem? c p | return r
  let note := match id? with
    | some id => s!"not graded: this is a copy of {id}; its hidden checks, statement lock and policy were not run. Run ./prove check {id} (the copy is for `#eval` experiments only)"
    | none => "not graded: this file has GAP regions, so it is a copy of an exercise; its hidden checks, statement lock and policy run only on the exercise itself: run ./prove check <ID>"
  return { r with met := false, note := some note }

/-- The last line of a check of an item with several files: `<ID>: done`, or `<ID>: not done (…)`
naming each file that is not done. -/
def itemSummary (id : String) (rs : Array ItemResult) : String :=
  let left := rs.filterMap fun r =>
    let name := (r.file.splitOn "/").getLastD r.file
    if r.met && !r.starter then none
    else if r.file.endsWith ".toml" then
      let n := if r.starter then r.decls.size else (r.findings.filter fun x => x.message.endsWith "has no answer yet").size
      some (if n > 0 then s!"{name}: {n} question{if n == 1 then "" else "s"} unanswered" else s!"{name}: an answer does not match yet")
    else some s!"{name}: {if r.starter then "GAP regions not filled yet" else "goal not met"}"
  if left.isEmpty then s!"{id}: done" else s!"{id}: not done ({"; ".intercalate left.toList})"

#guard itemSummary "07-05-ex3" #[{ id := "07-05-ex3", file := "a/T.lean", starter := false, target := .pass, observed := {}, met := true, findings := #[], log := "" },
  { id := "07-05-ex3", file := "a/ANSWERS.toml", starter := true, target := .pass, observed := {}, met := true, findings := #[], log := "", decls := #["x", "y"] }] ==
  "07-05-ex3: not done (ANSWERS.toml: 2 questions unanswered)"

/-- A job of the math package (its item's package, or a file under `math/`). -/
def Job.isMath (c : Ctx) : Job → Bool
  | .item f => f.pkg == .math
  | .file p => (relOf c p).startsWith "math/"
  | .skipped _ => false

/-- Run jobs, print each result, and return the combined exit code and the results. The same item
reached twice (a chapter check that walks a copy) is checked once. -/
def runJobs (c : Ctx) (jobs : Array Job) (opts : CheckOpts) : IO (UInt32 × Array ItemResult) := do
  let jobs := jobs.foldl (fun (acc : Array Job) j => match j with
    | .item f => if acc.any (fun | .item g => g.id == f.id | _ => false) then acc else acc.push j
    | _ => acc.push j) #[]
  let skipped := jobs.filterMap fun | .skipped why => some why | _ => none
  let jobs := jobs.filter fun | .skipped _ => false | _ => true
  for why in skipped do IO.println s!"advice: {why}"
  -- a named path that yields nothing to check is a usage problem (open-CP1-engine-requests §4)
  if jobs.isEmpty then IO.println "nothing to check"; return (if skipped.isEmpty then exitPass else exitSetup, #[])
  -- math items hold Mathlib in memory (about 2 GB resident with narrow imports, 7 GB with
  -- `import Mathlib`, measured on the pin): fewer at a time (`PROVE_MATH_JOBS`, default 2)
  let pool ← if jobs.any (Job.isMath c) then pure (((← IO.getEnv "PROVE_MATH_JOBS").bind (·.toNat?)).getD 2) else pure 4
  let rs ← parMap pool jobs fun
    | .item f => checkItem c f opts
    | .file p => return #[← markCopy c p (← checkPlainFile c p).1]
    | .skipped _ => return #[]
  let mut code := exitPass
  let mut all : Array ItemResult := #[]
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
      all := all ++ results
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
      -- an item of several files (a `.lean` file and `ANSWERS.toml`) ends with one line for the
      -- whole item, so a pass on one file is not read as the item's (Phase 5, 07-05-ex3)
      if results.size > 1 then
        if let .item f := j then IO.println (bold c (itemSummary f.id.toString results))
      if results.size > 0 && jobs.size > 1 then IO.println ""
  -- a starter in its starter state and a demo that shows its error are not passes (chapter 05
  -- round 1: "4 met, 0 not met" on untouched starters read as four passes)
  if jobs.size > 1 then
    let exp := if expected == 0 then "" else s!", {expected} as expected"
    IO.println s!"{starters} in starter state, {passed} passed{exp}, {notMet} not met"
  return (code, all)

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
  return (← runJobs c (← resolveJobs c target) { keep, reference }).1

/-- The jobs of `./prove check --all`: every item as shipped (compared with `expect`) and every protected
solution graded as a reference (compared with `goal`), in both packages. A capstone's other Lean
files (`templates/`, the canned replies under `impl/`), which a set run leaves out so that a
learner's `--capstone` run never elaborates a reply unread, are checked here on their own when
they have a sidecar, against its `expect` (AUTHORING §12 rule 1; policy-engine capstone review).
A reply with no sidecar is one whose plain `./prove check` output is the learner's evidence (the
essentials reply's "axioms outside this exercise's allow-list"), so a sidecar would change it. -/
def allJobs (c : Ctx) : IO (Array Job) := do
  let mut jobs := #[]
  for p in [Package.core, .math] do
    if ← (c.layout.chaptersDir p).isDir then jobs := jobs ++ (← jobsUnder c (c.layout.chaptersDir p) (fixtures := true))
  for d in ← setFolders c do
    jobs := jobs ++ (← setJobs c d none)
    if ((relOf c d).splitOn "/").contains "capstones" then
      for j in ← jobsUnder c d do
        if let .file p := j then
          if ← (p.withExtension "check.toml").pathExists then jobs := jobs.push j
  -- the bring-your-own-assistant contracts of the core package (`ai/byo/<lesson>/CONTRACT.lean`,
  -- AUTHORING §4.11): a `.lean` file with a `.check.toml` sidecar is checked like a capstone template
  -- (DECISIONS/open-26-requests.md §2)
  if ← (c.layout.root / "ai").isDir then
    for j in ← jobsUnder c (c.layout.root / "ai") do
      if let .file p := j then
        if ← (p.withExtension "check.toml").pathExists then jobs := jobs.push j
  return jobs

/-- Which part of `./prove check --all` to run (CI, AUTHORING §11): one package (`--core`, `--math`;
both when neither is given) and one shard of it (`--shard K/N`: the jobs whose position in the
package's job list is K modulo N, counted from 1, so the N shards together are exactly the
package's jobs and each item's shipped and reference checks land in the same shard). -/
structure AllScope where
  pkg : Option Package := none
  shard : Nat := 1
  shards : Nat := 1
  deriving BEq, Repr

def AllScope.parse (args : List String) : Except String AllScope := do
  let usage := "usage: ./prove check --all [--core | --math] [--shard K/N] [--sandbox]"
  let pkg ← match args.contains "--core", args.contains "--math" with
    | true, true => throw usage
    | true, false => pure (some Package.core)
    | false, true => pure (some Package.math)
    | false, false => pure none
  let (shard, shards) ← match args.dropWhile (· != "--shard") with
    | [] => pure (1, 1)
    | _ :: v :: _ =>
      match (v.splitOn "/").map String.toNat? with
      | [some k, some n] => if 1 ≤ k && k ≤ n then pure (k, n) else throw usage
      | _ => throw usage
    | _ => throw usage
  let known := ["--core", "--math", "--shard", "--sandbox", s!"{shard}/{shards}"]
  if args.any (!known.contains ·) then throw usage
  return { pkg, shard, shards }

#guard AllScope.parse [] == .ok {}
#guard AllScope.parse ["--core", "--shard", "2/4"] == .ok { pkg := some .core, shard := 2, shards := 4 }
#guard (AllScope.parse ["--core", "--math"]).toOption.isNone
#guard (AllScope.parse ["--shard", "5/4"]).toOption.isNone
#guard (AllScope.parse ["--shard"]).toOption.isNone
#guard (AllScope.parse ["--keep"]).toOption.isNone

/-- The jobs of a scope, in `allJobs` order. -/
def AllScope.select (c : Ctx) (s : AllScope) (jobs : Array Job) : Array Job :=
  let inPkg := match s.pkg with
    | some .math => jobs.filter (Job.isMath c)
    | some .core => jobs.filter (!Job.isMath c ·)
    | none => jobs
  (inPkg.zipIdx.filter fun (_, i) => i % s.shards + 1 == s.shard).map (·.1)

/-- `./prove check --all`: the shipped items, then the reference solutions; returns the exit code
and the reference results (`--sandbox` runs comparator on them). -/
def checkAllRefs (c : Ctx) (scope : AllScope := {}) : IO (UInt32 × Array ItemResult) := do
  let jobs := scope.select c (← allJobs c)
  let (a, _) ← runJobs c jobs {}
  IO.println "\nreference solutions"
  let (b, rs) ← runJobs c (jobs.filter (· matches .item _)) { reference := true }
  return (max a b, rs)

def cmdCheckAll (c : Ctx) (args : List String) : IO UInt32 := do
  match AllScope.parse args with
  | .ok scope => return (← checkAllRefs c scope).1
  | .error e => throw <| IO.userError e

end Prove
