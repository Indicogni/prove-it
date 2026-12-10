-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Spawn
import Prove.Check
import Prove.Sandbox
import Prove.Dev.Gen
import Worker.Golden
/-!
# Prove.Dev.Selftest
The selftest (AUTHORING §8.7). Two planted corpora: `tools/selftest/variants/` on the course
`tools/selftest/course/`, and the grader's attack corpus `tools/selftest/attacks/cases/` on
`tools/selftest/attacks/course/`. For every row: copy the corpus course to
`.prove-out/selftest/<corpus>-<slug>/`, copy the row's files over the item's folder, run
`./prove --root <copy> --no-color <command> <item>` as a separate process, and compare the exit
code, the verdict, the failing check and the message with `variant.toml`. Then re-run the
extractor golden tests in `tools/selftest/golden/` through `Worker.Golden.checkDir` (the WORKER
builder's format). Layout: tools/selftest/README.md.
Owner: CLI builder.
-/

namespace Prove
open Common System Lean

/-- `key = "value"` / `key = 'value'` / `key = 12` lines; `#` comments. -/
def parseVariant (text : String) : Array (String × String) :=
  (Text.splitLines text).filterMap fun l => do
    let l := Text.trim l
    guard (!l.startsWith "#" && !l.isEmpty)
    let k :: rest@(_ :: _) := l.splitOn "=" | none
    let v := Text.trim ("=".intercalate rest)
    let q := v.toList.headD ' '
    if q == '"' || q == '\'' then
      return (Text.trim k, String.ofList ((v.toList.drop 1).takeWhile (· != q)))
    return (Text.trim k, Text.trim ((v.splitOn "#").headD v))

#guard parseVariant "row = \"a # b\"  # c\nexit = 1 # x\nmessage = 'x = y'\n" ==
  #[("row", "a # b"), ("exit", "1"), ("message", "x = y")]

partial def copyTree (src dst : FilePath) : IO Unit := do
  IO.FS.createDirAll dst
  for n in ← listDir src do
    if n.startsWith "." then continue
    if ← (src / n).isDir then copyTree (src / n) (dst / n)
    else IO.FS.writeBinFile (dst / n) (← IO.FS.readBinFile (src / n))

/-- `["a", "b"]` (a `variant.toml` list value) as its strings. -/
def parseList (v : String) : Array String :=
  ((v.splitOn "\"").toArray.zipIdx.filter (·.2 % 2 == 1)).map (·.1)

#guard parseList "[\"vocabulary\", \"policy\"]" == #["vocabulary", "policy"]

/-- A planted corpus: a fixture course and one folder per row (tools/selftest/README.md). -/
structure Corpus where
  name : String
  course : FilePath
  cases : FilePath

def corpora (c : Ctx) : Array Corpus :=
  let st := c.engineRoot / "tools" / "selftest"
  #[{ name := "variants", course := st / "course", cases := st / "variants" },
    { name := "attacks", course := st / "attacks" / "course", cases := st / "attacks" / "cases" }]

/-- The checks of the failing lines `  <slug>: …` in `./prove check` output (advice excluded;
"engine incomplete" counts as a failure no list can tolerate). -/
def failingSlugs (out : String) : Array String :=
  (out.splitOn "\n").toArray.filterMap fun l => do
    let rest ← Text.dropPrefix? l "  "
    guard (!rest.startsWith " ")
    if rest.startsWith "engine incomplete" then return "engine incomplete"
    let slug := (rest.splitOn ":").headD ""
    -- only a check's own slug: the indented lines of a Lean message (`  hNoEdit`) are not findings
    guard (slug != "advice" && (CheckId.ofSlug? slug).isSome && rest.startsWith (slug ++ ": "))
    return slug

#guard failingSlugs "x\n  policy: `grind` is not\n  hNoEdit\n  advice: a\n  engine incomplete: w" == #["policy", "engine incomplete"]

/-- An engine copy inside a row's scratch course (`iso = true`): the `lakefile.toml`, links to the
engine's `tools`, `site`, `chapters` and `math`, a copy of `generated/`, and copies of the two
binaries (the worker last, so it is not older than `prove`). A row whose learner code rewrites
the engine's own files (red-team round 2) then touches only this copy. Returns its `prove`. -/
def isolatedEngine (c : Ctx) (root : FilePath) : IO FilePath := do
  let e := root / ".engine"
  let bin := e / ".lake" / "build" / "bin"
  IO.FS.createDirAll bin
  IO.FS.writeFile (e / "lakefile.toml") (← IO.FS.readFile (c.engineRoot / "lakefile.toml"))
  for d in ["tools", "site", "chapters", "math"] do
    if ← (c.engineRoot / d).pathExists then
      discard <| IO.Process.output { cmd := "ln", args := #["-s", (c.engineRoot / d).toString, (e / d).toString] }
  copyTree (c.engineRoot / "generated") (e / "generated")
  let prove := bin / (← IO.appPath).fileName.getD "prove"
  IO.FS.writeBinFile prove (← IO.FS.readBinFile (← IO.appPath))
  IO.FS.writeBinFile (bin / (c.workerExe.fileName.getD "prove-worker")) (← IO.FS.readBinFile c.workerExe)
  for f in [prove, bin / (c.workerExe.fileName.getD "prove-worker")] do
    discard <| IO.Process.output { cmd := "chmod", args := #["+x", f.toString] }
  return prove

/-- Run one row; return `none` when it behaved, else what differed (and the output).
`role = "reference"` puts the row's files over the protected solution too and grades it with
`--reference`, as CI grades a reference solution. A `pass` row may list checks under `stubbed`
or `tolerate`: their failures (and only theirs) are accepted in place of "goal met". -/
def runVariant (c : Ctx) (k : Corpus) (dir : FilePath) : IO (Option String) := do
  let kv := parseVariant (← IO.FS.readFile (dir / "variant.toml"))
  let get := fun k => (kv.find? (·.1 == k)).map (·.2)
  let slug := dir.fileName.getD "variant"
  let root := c.engineRoot / outDirName / "selftest" / s!"{k.name}-{slug}"
  if ← root.isDir then IO.FS.removeDirAll root
  copyTree k.course root
  let item := (get "item").getD ""
  let some id := ItemId.parse? item | return some s!"bad item `{item}` in variant.toml"
  -- `copy = "<from> <to>"`: copy a folder inside the scratch course (a learner's backup copy, or
  -- the planted chapter under another number so that its item sits at a later lesson), before
  -- the item is resolved
  -- (several pairs in a row: `"<from> <to> <from2> <to2>"`)
  if let some cp := get "copy" then
    let ws := (cp.splitOn " ").filter (· != "")
    if ws.isEmpty || ws.length % 2 != 0 then return some s!"bad copy `{cp}` in variant.toml"
    for i in [0:ws.length / 2] do
      copyTree (root / ws[2 * i]!) (root / ws[2 * i + 1]!)
  let .ok f ← resolveItem { root } id | return some s!"item {item} is not in the planted course"
  let reference := get "role" == some "reference"
  -- `remove = ["A.lean"]`: delete files from the item folder (a deleted or renamed learner file)
  for n in ((get "remove").map parseList).getD #[] do
    if ← (f.dir / n).pathExists then IO.FS.removeFile (f.dir / n)
  -- `dest = "<folder>"`: the row's files go to that folder of the scratch course (a new example
  -- file) instead of the item's folder
  let destDir := match get "dest" with
    | some d => root / d
    | none => f.dir
  IO.FS.createDirAll destDir
  for n in ← listDir dir do
    if n != "variant.toml" then
      let bytes ← IO.FS.readBinFile (dir / n)
      IO.FS.writeBinFile (destDir / n) bytes
      if reference && n.endsWith ".lean" then IO.FS.writeBinFile (f.solutionDir / n) bytes
  -- `empty = [".prove-out/progress.json"]`: empty files at course-relative paths (an
  -- interrupted write); `symlink = "<link> <target>"`: a symbolic link in the scratch course
  for n in ((get "empty").map parseList).getD #[] do
    if let some d := (root / n).parent then IO.FS.createDirAll d
    IO.FS.writeFile (root / n) ""
  -- `move = "<from> <to>"`: move a file of the scratch course (a learner file kept elsewhere, then
  -- linked back with `symlink`)
  if let some mv := get "move" then
    match mv.splitOn " " with
    | [a, b] =>
      if let some d := (root / b).parent then IO.FS.createDirAll d
      IO.FS.rename (root / a) (root / b)
    | _ => return some s!"bad move `{mv}` in variant.toml"
  if let some sl := get "symlink" then
    match sl.splitOn " " with
    | [a, b] => discard <| IO.Process.output { cmd := "ln", args := #["-s", b, (root / a).toString] }
    | _ => return some s!"bad symlink `{sl}` in variant.toml"
  let cmd := ((get "command").getD "check").splitOn " " |>.toArray
  let cmd := if reference then cmd.push "--reference" else cmd
  -- `target` (with `cwd`, a folder of the scratch course) replaces the item ID: a path as a
  -- learner types it, such as `./A.lean`
  let cwd := (get "cwd").map (root / ·)
  let exe ← if get "iso" == some "true" then isolatedEngine c root else IO.appPath
  -- `touch_worker = "true"` (with `iso`): another process rebuilding the worker during the check,
  -- simulated by bumping the isolated worker's modification time for 3 s in the background
  -- (`touch -c` never creates the file; the loop is killed and awaited before the verdict checks
  -- and the cleanup, which raced a late `touch` with ENOTEMPTY)
  let toucher ← if get "touch_worker" == some "true" then
      let w := (exe.parent.getD ".") / (c.workerExe.fileName.getD "prove-worker")
      some <$> IO.Process.spawn { cmd := "sh", args := #["-c",
        s!"i=0; while [ $i -lt 60 ]; do touch -c '{w}' 2>/dev/null; sleep 0.05; i=$((i+1)); done"] }
    else pure none
  -- `target = "none"`: the command takes no item argument (`my-proofs init`, `dev labs`)
  let tgt := (get "target").getD item
  let r ← runWithTimeout exe.toString (#["--root", root.toString, "--no-color"] ++
      (if tgt == "none" then cmd else cmd.push tgt))
    cwd #[("NO_COLOR", some "1")] 600
  if let some ch := toucher then
    ch.kill
    discard ch.wait
  let out := r.stdout ++ r.stderr
  let code := r.exitCode.getD 99
  let tolerated := ((get "stubbed").map parseList).getD #[] ++ ((get "tolerate").map parseList).getD #[]
  let fails := failingSlugs out
  let toleratedOnly := code == 1 && !fails.isEmpty && fails.all tolerated.contains &&
    (out.splitOn "goal not met:").length > 1
  let mut diffs := #[]
  let verdict := (get "verdict").getD ""
  if let some e := get "exit" then
    unless e == toString code || (verdict == "pass" && toleratedOnly) do
      diffs := diffs.push s!"exit {code}, expected {e}"
  let verdictOk : Bool := match verdict with
    | "pass" => (out.splitOn "goal met:").length > 1 || toleratedOnly
    | "starter" => (out.splitOn "starter state:").length > 1
    | "fail" => code == 1 && (out.splitOn "goal met:").length == 1
    | _ => true
  unless verdictOk do diffs := diffs.push s!"verdict is not `{verdict}`"
  if let some ch := get "check" then
    unless (out.splitOn s!"  {ch}:").length > 1 do diffs := diffs.push s!"no failing `{ch}` line"
  -- `message` and `also`: regexes the output must match
  for k in ["message", "also"] do
    if let some m := get k then
      unless Regex.findStr m out do diffs := diffs.push s!"output does not match /{m}/"
  -- `absent`: a regex the output must not match (a wrong or internal message)
  if let some m := get "absent" then
    if Regex.findStr m out then diffs := diffs.push s!"output matches /{m}/, which must be absent"
  -- `log`: a regex the item's raw log must match (lines the learner reads only there)
  if let some m := get "log" then
    let lf := root / outDirName / s!"{item}.log"
    let text ← if ← lf.pathExists then IO.FS.readFile lf else pure ""
    unless Regex.findStr m text do diffs := diffs.push s!"the raw log does not match /{m}/"
  -- `log_absent`: a regex the item's raw log must not match (an answer the log must not show)
  if let some m := get "log_absent" then
    let lf := root / outDirName / s!"{item}.log"
    unless ← lf.pathExists do diffs := diffs.push "no raw log was written"
    if (← lf.pathExists) && Regex.findStr m (← IO.FS.readFile lf) then
      diffs := diffs.push s!"the raw log matches /{m}/, which must be absent"
  -- `max_grade_mb`: the clean grading process's peak memory, from the raw log's `peak memory:` line
  -- (Phase 5: a grader that read `import Mathlib` four times peaked at 22 GB)
  if let some mb := (get "max_grade_mb").bind String.toNat? then
    let lf := root / outDirName / s!"{item}.log"
    let text ← if ← lf.pathExists then IO.FS.readFile lf else pure ""
    let peak := ((text.splitOn "peak memory: grader ").getD 1 "").takeWhile Char.isDigit |>.toString.toNat?
    match peak with
    | some p => if p == 0 || p > mb then diffs := diffs.push s!"the grader's peak memory was {p} MB, more than {mb} MB (or not measured)"
    | none => diffs := diffs.push "the raw log has no `peak memory: grader` line"
  -- `max_seconds`: the whole run's wall-clock bound (a process that learner code started must
  -- not keep the check waiting)
  if let some ms := (get "max_seconds").bind String.toNat? then
    if r.elapsedMs > ms * 1000 then diffs := diffs.push s!"took {r.elapsedMs / 1000} s, more than {ms} s"
  if diffs.isEmpty then
    IO.FS.removeDirAll root
    return none
  return some s!"{", ".intercalate diffs.toList}\n{"\n".intercalate ((out.splitOn "\n").map ("      " ++ ·))}"

/-- Golden extractor tests (WORKER builder's format and comparison, `Worker.Golden.checkDir`). -/
def runGolden (c : Ctx) : IO (Array String) :=
  Worker.Golden.checkDir c.workerExe (c.engineRoot / "tools" / "selftest" / "golden")

/-- `./prove dev selftest [<row>…]`: every planted row of every corpus must produce its verdict,
then the extractor golden cases must match. Names select rows by folder name. -/
def cmdDevSelftest (c : Ctx) (args : List String) : IO UInt32 := do
  let mut rows : Array (Corpus × FilePath) := #[]
  for k in corpora c do
    for n in ← listDir k.cases do
      if args.isEmpty || args.contains n then rows := rows.push (k, k.cases / n)
  -- `needs = "math"`: a row on a Mathlib item runs only where the math package is set up
  let math ← try discard <| mathLeanPath c; pure true catch _ => pure false
  let needsMath := fun (d : FilePath) => do
    return ((parseVariant (← IO.FS.readFile (d / "variant.toml"))).find? (·.1 == "needs")).map (·.2) == some "math"
  -- a Mathlib row holds several GB while it runs: those run one at a time (`PROVE_MATH_JOBS`,
  -- default 1), after the others, which run eight at a time, or one per hardware thread where
  -- there are fewer (each row starts two workers: eight rows on a 4-core CI runner pushed row 42's
  -- crashing `#eval` past its 60 s limit)
  let mut mathRows : Array (Corpus × FilePath) := #[]
  let mut coreRows : Array (Corpus × FilePath) := #[]
  for r in rows do
    if ← needsMath r.2 then mathRows := mathRows.push r else coreRows := coreRows.push r
  rows := coreRows ++ mathRows
  let mathJobs := ((← IO.getEnv "PROVE_MATH_JOBS").bind String.toNat?).getD 1
  -- `needs = "sandbox"`: a row that runs `lake comparator` runs only where `bwrap` works
  let sandbox := (← sandboxProblem?).isNone
  let coreJobs := min 8 (max 1 (System.Platform.Internal.getHardwareConcurrency ()).toNat)
  let rs ← parMap coreJobs coreRows fun (k, d) => do
    let needs := ((parseVariant (← IO.FS.readFile (d / "variant.toml"))).find? (·.1 == "needs")).map (·.2)
    if needs == some "sandbox" && !sandbox then return some "@skip-sandbox" else runVariant c k d
  let rs := rs ++ (← parMap (max 1 mathJobs) mathRows fun (k, d) => do
    if !math then return some "@skip" else runVariant c k d)
  let mut bad := 0
  for ((k, d), r) in rows.zip rs do
    let slug := s!"{k.name}/{d.fileName.getD ""}"
    let row := ((parseVariant (← IO.FS.readFile (d / "variant.toml"))).find? (·.1 == "row")).map (·.2) |>.getD ""
    match r with
    | .ok (some "@skip") => IO.println s!"skip  {slug}  (the math package is not set up: cd math && lake exe cache get)"
    | .ok (some "@skip-sandbox") => IO.println s!"skip  {slug}  (sandbox available: no; see ./prove doctor)"
    | .ok none => IO.println s!"ok    {slug}  {row}"
    | .ok (some why) => bad := bad + 1; IO.println s!"FAIL  {slug}  {row}\n      {why}"
    | .error e => bad := bad + 1; IO.println s!"FAIL  {slug}  {e}"
  -- the authoring lints of `dev gen` on each planted course (each starter equals the challenge
  -- rebuilt from its solution; headers decode; no placeholder in a solution)
  let mut lint : Array String := #[]
  if args.isEmpty then
    for k in corpora c do
      let kc := { c with layout := { root := k.course } }
      for pkg in [Package.core, .math] do
        for n in ← listDir (kc.layout.chaptersDir pkg) do
          lint := lint ++ (← lintItems kc (kc.layout.chaptersDir pkg / n))
      for d in ← setFolders kc do lint := lint ++ (← lintItems kc d)
    for p in lint do IO.println s!"FAIL  lint: {p}"
    IO.println s!"authoring lints on the planted courses: {if lint.isEmpty then "clean" else s!"{lint.size} problems"}"
  bad := bad + lint.size
  let golden ← if args.isEmpty then runGolden c else pure #[]
  for f in golden do IO.println s!"FAIL  golden: {f}"
  if args.isEmpty then
    IO.println s!"golden extractor cases: {if golden.isEmpty then "all match" else s!"{golden.size} failing"}"
  IO.println s!"{rows.size} rows; {bad + golden.size} failing"
  return if bad + golden.size == 0 then exitPass else exitFail

end Prove
