-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
import Prove.Sandbox
import Prove.Cmd.MyProofs
/-!
# Prove.Cmd.Doctor
`./prove doctor` (AUTHORING §8.1, §8.2): the commit `lean --version` prints against `lean.commit` in
`tools.lock` (never the version string); the Mathlib revision and oleans if `math/` is set up; disk
free; a tiny real elaboration through the worker (core, and Mathlib if its oleans are present);
"sandbox available: yes/no" (bwrap with unprivileged user namespaces); an editor hint; the last line
is "Ready." or "Not ready: …" (exit 2). `--project <dir>` checks a standalone project (an export of
`my-proofs/`, or a `lake new` project) against the course pins: its `lean-toolchain` equals the
course's, its lakefile requires Mathlib (if at all) at the course's tag, its `lake-manifest.json`
records the pinned Mathlib commit, and Mathlib's build is downloaded.
Owner: CLI builder.
-/

namespace Prove
open Common System

def lockValue (text key : String) : Option String :=
  (Text.splitLines text).findSome? fun l =>
    match l.splitOn "=" with
    | [k, v] => if Text.trim k == key then some (Text.trim v) else none
    | _ => none

def commitOf (versionLine : String) : Option String :=
  match versionLine.splitOn "commit " with
  | _ :: rest :: _ => some (String.ofList (rest.toList.takeWhile Char.isAlphanum))
  | _ => none

#guard commitOf "Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117b, Release)" == some "611c117b"

def run? (cmd : String) (args : Array String) : IO (Option IO.Process.Output) := do
  try return some (← IO.Process.output { cmd, args }) catch _ => return none

/-- A tiny real elaboration through the worker; `none` when it worked. -/
def doctorElab (c : Ctx) (name text : String) (pkg : Package) : IO (Option String) := do
  let f := c.layout.outDir / "doctor" / s!"{name}.lean"
  IO.FS.createDirAll (c.layout.outDir / "doctor")
  IO.FS.writeFile f text
  try
    let (r, _) ← checkPlainFile c f (pkg? := some pkg)
    return if r.met then none else some s!"expected pass, got {r.observed.describe}"
  catch e => return some (toString e)

/-- The Mathlib item `./prove doctor` grades end to end (`import Mathlib`, a two-line solution). -/
def doctorMathId : String := "30-01-ex1"

/-- What the editor's Lean server and the editor need beside a check, in MB (the server maps the same
`.olean` files, so it adds its own working memory, not a second copy of Mathlib). -/
def editorMb : Nat := 4096

/-- Total memory in MB (`MemTotal` of `/proc/meminfo`); `none` where it is not reported. -/
def memTotalMb? : IO (Option Nat) := do
  try
    for l in (← IO.FS.readFile "/proc/meminfo").splitOn "\n" do
      if l.startsWith "MemTotal:" then
        return (String.ofList (l.toList.filter Char.isDigit)).toNat?.map (· / 1024)
    return none
  catch _ => return none

/-- Grade `doctorMathId`'s reference solution through the real worker and grading process, as
`./prove check` does (Phase 5: a grader that held four Mathlib environments reached 22 GB, and
doctor said "Ready." without running this path). `ok (some (grader, worker))` peak kB on a pass,
`ok none` when the course has no such item (a fixture course); the item's raw log is kept. -/
def doctorMathItem (c : Ctx) : IO (Except String (Option (Nat × Nat))) := do
  let some id := ItemId.parse? doctorMathId | return .ok none
  let .ok f ← resolveItem c.layout id | return .ok none
  let log := c.layout.logFile doctorMathId
  let saved ← if ← log.pathExists then some <$> IO.FS.readFile log else pure none
  try
    let rs ← checkItem c f { reference := true }
    let some r := rs[0]? | return .error s!"grading {doctorMathId} gave no result"
    unless r.met do return .error s!"grading {doctorMathId}'s reference solution did not pass ({r.observed.describe}); see {r.log}"
    return .ok (some r.peakKb)
  catch e => return .error s!"grading {doctorMathId} through the worker and the grader failed: {e}"
  finally
    if let some t := saved then IO.FS.writeFile log t

/-- The `rev` a lakefile requires Mathlib at: `none` when it does not require Mathlib, `some none`
when the requirement names no revision. `lakefile.toml` is read with Lake's TOML parser;
`lakefile.lean` by its `require mathlib … @ "rev"` line. -/
def mathlibRequire (dir : FilePath) : IO (Option (Option String)) := do
  let toml := dir / "lakefile.toml"
  if ← toml.pathExists then
    let ictx := Lean.Parser.mkInputContext (← IO.FS.readFile toml) toml.toString
    match ← (Lake.Toml.loadToml ictx).toBaseIO with
    | .error _ => return none
    | .ok t =>
      let reqs : Array Lake.Toml.Value := match t.find? `require with
        | some (.array _ xs) => xs
        | _ => #[]
      for r in reqs do
        if let .table' _ rt := r then
          if let some (.string _ "mathlib") := rt.find? `name then
            return some (match rt.find? `rev with | some (.string _ v) => some v | _ => none)
      return none
  let lean := dir / "lakefile.lean"
  if ← lean.pathExists then
    for l in Text.splitLines (← IO.FS.readFile lean) do
      let t := Text.trim l
      if t.startsWith "require mathlib" || t.startsWith "require \"leanprover-community\" / \"mathlib\"" then
        return some (match t.splitOn "@" with
          | [_, r] => some ((Text.trim r).replace "\"" "" |>.replace "git " "")
          | _ => none)
  return none

/-- `./prove doctor --project <dir>`. -/
def cmdDoctorProject (c : Ctx) (target : String) : IO UInt32 := do
  let dir ← absPath target
  unless ← dir.isDir do throw <| IO.userError s!"usage: {target} is not a folder"
  let mut problems := #[]
  let want ← courseToolchain c
  let tc := dir / "lean-toolchain"
  if ← tc.pathExists then
    let got := Text.trim (← IO.FS.readFile tc)
    if got == want then IO.println s!"toolchain: {got} equals the course pin"
    else problems := problems.push s!"lean-toolchain says `{got}`, the course pins `{want}`; write `{want}` into {target}/lean-toolchain (then `lake update` if it requires Mathlib)"
  else problems := problems.push s!"{target} has no lean-toolchain file; write `{want}` into it"
  let hasLakefile := (← (dir / "lakefile.toml").pathExists) || (← (dir / "lakefile.lean").pathExists)
  if hasLakefile then IO.println "lakefile: found"
  else problems := problems.push s!"{target} has no lakefile.toml or lakefile.lean; it is not a Lake project (`lake new` makes one, or `./prove my-proofs export`)"
  let lockFile := if ← (c.layout.root / "tools.lock").pathExists then c.layout.root / "tools.lock" else c.engineRoot / "tools.lock"
  let lock ← IO.FS.readFile lockFile
  let tag := (lockValue lock "mathlib.tag").getD ""
  let rev := (lockValue lock "mathlib.rev").getD ""
  match ← mathlibRequire dir with
  | none => IO.println "mathlib: not required (a core project)"
  | some r =>
    match r with
    | some v =>
      if v == tag || v == rev then IO.println s!"mathlib: required at {v}, the course's"
      else problems := problems.push s!"the lakefile requires Mathlib at `{v}`, the course pins `{tag}`; change it to `{tag}`, then run `lake update` and `lake exe cache get`"
    | none => problems := problems.push s!"the lakefile requires Mathlib without a revision; add `rev = \"{tag}\"` (an unpinned Mathlib moves with every `lake update`)"
    let manifest := dir / "lake-manifest.json"
    if ← manifest.pathExists then
      let got := ((jArr (← readJson manifest) "packages").find? (jStr · "name" == "mathlib")).map (jStr · "rev") |>.getD ""
      if got == rev then IO.println s!"lake-manifest.json: Mathlib commit {got.take 8} is the course's"
      else if got.isEmpty then problems := problems.push "lake-manifest.json does not list Mathlib yet; run `lake update` in the project"
      else problems := problems.push s!"lake-manifest.json pins Mathlib at {got.take 8}, the course at {rev.take 8}; with the lakefile fixed, run `lake update`, then `lake exe cache get`"
    else problems := problems.push "no lake-manifest.json yet; run `lake exe cache get` in the project: it fetches Mathlib at the lakefile's tag, writes the manifest and downloads Mathlib's build"
    let olean := dir / ".lake" / "packages" / "mathlib" / ".lake" / "build" / "lib" / "lean" / "Mathlib.olean"
    if ← olean.pathExists then IO.println "mathlib build: downloaded"
    else problems := problems.push "Mathlib's build is not downloaded; run `lake exe cache get` in the project before `lake build` (building Mathlib from source takes hours)"
  for p in problems do IO.println s!"problem: {p}"
  IO.println (if problems.isEmpty then "Ready." else s!"Not ready: fix the problems above, then run ./prove doctor --project {target} again.")
  return if problems.isEmpty then exitPass else exitSetup

/-- `./prove doctor [--project <dir>]`. -/
def cmdDoctor (c : Ctx) (args : List String) : IO UInt32 := do
  if args.contains "--project" then
    match args.filter (· != "--project") with
    | [d] => return ← cmdDoctorProject c d
    | _ => throw <| IO.userError "usage: ./prove doctor --project <dir>"
  let mut problems := #[]
  let lockFile := if ← (c.layout.root / "tools.lock").pathExists then c.layout.root / "tools.lock" else c.engineRoot / "tools.lock"
  let want := lockValue (← IO.FS.readFile lockFile) "lean.commit" |>.getD ""
  match ← run? "lean" #["--version"] with
  | some o =>
    let have_ := (commitOf o.stdout).getD ""
    if !have_.isEmpty && want.startsWith have_ then IO.println s!"toolchain: lean commit {have_} matches tools.lock"
    else problems := problems.push s!"lean commit {have_} differs from tools.lock ({want}); run scripts/get-tools.sh"
  | none => problems := problems.push "`lean` is not on PATH; run scripts/get-tools.sh"
  let manifest := c.layout.root / "math" / "lake-manifest.json"
  let olean := c.layout.root / "math" / ".lake" / "packages" / "mathlib" / ".lake" / "build" / "lib" / "lean" / "Mathlib.olean"
  let mathReady ← olean.pathExists
  if ← manifest.pathExists then
    let rev := ((jArr (← readJson manifest) "packages").find? (jStr · "name" == "mathlib")).map (jStr · "rev") |>.getD "?"
    IO.println (if mathReady then s!"mathlib: rev {rev}; its build is downloaded"
      else s!"mathlib: not needed until 30-01 (rev {rev}; its build is not downloaded yet, which is expected: 30-01 runs `cd math && lake exe cache get`)")
  if !System.Platform.isWindows then
    if let some o ← run? "df" #["-Pk", c.layout.root.toString] then
      let cols := ((o.stdout.splitOn "\n")[1]?.getD "").splitOn " " |>.filter (· != "")
      if let some kb := cols[3]? >>= String.toNat? then IO.println s!"disk free: {kb / 1048576} GB"
  match ← doctorElab c "DoctorCore" "theorem doctor_core : 2 + 2 = 4 := by decide\n" .core with
  | none => IO.println "elaboration (core): ok"
  | some e => problems := problems.push s!"a one-line core file did not elaborate: {e}"
  if mathReady then
    match ← doctorMathItem c with
    | .error e => problems := problems.push e
    | .ok none =>
      match ← doctorElab c "DoctorMath" "import Mathlib.Tactic.Ring\ntheorem doctor_math (a b : Nat) : a + b = b + a := by ring\n" .math with
      | none => IO.println "elaboration (Mathlib): ok"
      | some e => problems := problems.push s!"a one-line Mathlib file did not elaborate: {e}"
    | .ok (some (g, w)) =>
      let needMb := (max g w) / 1024 + editorMb
      IO.println s!"grading (Mathlib): ok; {doctorMathId} graded through the worker and the clean grader; peak memory {w / 1024} MB (worker), {g / 1024} MB (grader)"
      if let some totalMb ← memTotalMb? then
        IO.println s!"memory: {totalMb / 1024} GB; a Mathlib check needs about {needMb / 1024} GB with the editor's Lean server open"
        if totalMb < needMb then
          IO.println s!"warning: this machine has {totalMb / 1024} GB of memory, less than the {needMb / 1024} GB a Mathlib check needs with the editor open; close the editor (or other programs) while ./prove checks a Mathlib item, or use the Codespace"
  -- the trust ladder of 41-05: `--sandbox` (comparator) and `lake check` both need `bwrap`
  match ← sandboxProblem? with
  | none => IO.println "sandbox available: yes (`./prove check <ID> --sandbox` runs lake comparator here, and `lake check` can check an exported project)"
  | some why => IO.println s!"sandbox available: no ({why}); the sandboxed verdict comes from CI"
  IO.println "editor: open this folder in VS Code with the Lean 4 extension; it reads lean-toolchain"
  for p in problems do IO.println s!"problem: {p}"
  IO.println (if problems.isEmpty then "Ready." else "Not ready: fix the problems above, then run ./prove doctor again.")
  return if problems.isEmpty then exitPass else exitSetup

end Prove
