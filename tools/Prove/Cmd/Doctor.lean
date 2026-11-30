-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
import Prove.Course
import Prove.Check
/-!
# Prove.Cmd.Doctor
`./prove doctor` (AUTHORING §8.1, §8.2): the commit `lean --version` prints against `lean.commit` in
`tools.lock` (never the version string); the Mathlib revision and oleans if `math/` is set up; disk
free; a tiny real elaboration through the worker (core, and Mathlib if its oleans are present);
"sandbox available: yes/no" (bwrap with unprivileged user namespaces); an editor hint; the last line
is "Ready." or "Not ready: …" (exit 2). `--project` lands before 09-06.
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

/-- `./prove doctor [--project <dir>]`. -/
def cmdDoctor (c : Ctx) (args : List String) : IO UInt32 := do
  if args.contains "--project" then notImplementedIO "Prove.cmdDoctor --project (lands before 09-06)"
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
    IO.println s!"mathlib: rev {rev}; oleans {if mathReady then "present" else "not downloaded (cd math && lake exe cache get, in 30-01)"}"
  if !System.Platform.isWindows then
    if let some o ← run? "df" #["-Pk", c.layout.root.toString] then
      let cols := ((o.stdout.splitOn "\n")[1]?.getD "").splitOn " " |>.filter (· != "")
      if let some kb := cols[3]? >>= String.toNat? then IO.println s!"disk free: {kb / 1048576} GB"
  match ← doctorElab c "DoctorCore" "theorem doctor_core : 2 + 2 = 4 := by decide\n" .core with
  | none => IO.println "elaboration (core): ok"
  | some e => problems := problems.push s!"a one-line core file did not elaborate: {e}"
  if mathReady then
    match ← doctorElab c "DoctorMath" "import Mathlib.Tactic.Ring\ntheorem doctor_math (a b : Nat) : a + b = b + a := by ring\n" .math with
    | none => IO.println "elaboration (Mathlib): ok"
    | some e => problems := problems.push s!"a one-line Mathlib file did not elaborate: {e}"
  let bw ← run? "bwrap" #["--unshare-user", "--ro-bind", "/", "/", "true"]
  IO.println s!"sandbox available: {if (bw.map (·.exitCode == 0)).getD false then "yes" else "no (the sandboxed verdict comes from CI)"}"
  IO.println "editor: open this folder in VS Code with the Lean 4 extension; it reads lean-toolchain"
  for p in problems do IO.println s!"problem: {p}"
  IO.println (if problems.isEmpty then "Ready." else "Not ready: fix the problems above, then run ./prove doctor again.")
  return if problems.isEmpty then exitPass else exitSetup

end Prove
