-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Prove.Ctx
/-!
# Prove.Spawn
Running `prove-worker` as a child process (AUTHORING §8.1): one file per process, the parent
enforces the wall-clock timeout and kills the child, `LEAN_BACKTRACE=0` always, and math items
run with the math package's `LEAN_PATH` (read once with `lake env` inside `math/`), so they see Mathlib. A crash, loop or memory blow-up
of the child kills only that file's check.
Owner: CLI builder.
-/

namespace Prove
open Common System

structure ProcResult where
  /-- `none` when the parent killed the child at the timeout. -/
  exitCode : Option UInt32
  stdout : String
  stderr : String
  elapsedMs : Nat
  deriving Repr, Inhabited

def ProcResult.timedOut (r : ProcResult) : Bool := r.exitCode.isNone

/-- At most `cap` bytes of a file as text (bytes that are not UTF-8 are read one by one), with a
note when it was cut. -/
def readCapped (p : FilePath) (cap : Nat := 4000000) : IO String := do
  let h ← IO.FS.Handle.mk p .read
  let mut buf := ByteArray.empty
  let mut cut := false
  repeat
    let chunk ← h.read 65536
    if chunk.isEmpty then break
    if buf.size + chunk.size > cap then
      buf := buf ++ chunk.extract 0 (cap - buf.size); cut := true; break
    buf := buf ++ chunk
  let text := match String.fromUTF8? buf with
    | some t => t
    | none => String.ofList (buf.toList.map fun b => Char.ofNat b.toNat)
  return if cut then text ++ s!"\n… (output cut at {cap} bytes)" else text

/-- Kill a child's whole process group with `SIGKILL` (POSIX; the child was started with `setsid`). -/
def killGroupHard (pid : UInt32) : IO Unit := do
  try discard <| IO.Process.output { cmd := "/bin/sh", args := #["-c", "kill -9 -- -$0 2>/dev/null; exit 0", toString pid] }
  catch _ => pure ()

/-- Run a command with a wall-clock limit that bounds the whole run (red-team round 2). On POSIX
the child starts in its own process group (`setsid`) with its standard output and error sent to
temporary files, not pipes: a process that code in the learner's file starts inherits those files,
so it can never keep this call waiting, and the group is killed when the child exits or at the
deadline. Windows keeps pipes (it has no process groups). -/
def runWithTimeout (cmd : String) (args : Array String) (cwd : Option FilePath)
    (env : Array (String × Option String)) (timeoutSec : Nat) : IO ProcResult := do
  let t0 ← IO.monoMsNow
  let deadline := t0 + timeoutSec * 1000
  if System.Platform.isWindows then
    let child ← IO.Process.spawn { cmd, args, cwd, env, stdin := .null, stdout := .piped, stderr := .piped }
    let outTask ← IO.asTask child.stdout.readToEnd .dedicated
    let errTask ← IO.asTask child.stderr.readToEnd .dedicated
    let mut code : Option UInt32 := none
    repeat
      if let some c ← child.tryWait then code := some c; break
      if (← IO.monoMsNow) ≥ deadline then
        child.kill
        discard <| child.wait
        break
      IO.sleep 20
    let out := match outTask.get with | .ok s => s | .error _ => ""
    let err := match errTask.get with | .ok s => s | .error _ => ""
    return { exitCode := code, stdout := out, stderr := err, elapsedMs := (← IO.monoMsNow) - t0 }
  let (_, po) ← IO.FS.createTempFile
  let (_, pe) ← IO.FS.createTempFile
  try
    let child ← IO.Process.spawn {
      cmd := "/bin/sh", args := #["-c", "o=$1; e=$2; shift 2; exec \"$@\" >\"$o\" 2>\"$e\"", "prove", po.toString, pe.toString, cmd] ++ args,
      cwd, env, stdin := .null, stdout := .null, stderr := .null, setsid := true }
    let mut code : Option UInt32 := none
    repeat
      if let some c ← child.tryWait then code := some c; break
      if (← IO.monoMsNow) ≥ deadline then break
      IO.sleep 20
    -- the group: processes the child started (an `#eval` that spawns `sleep`) end with it
    try child.kill catch _ => pure ()
    if code.isNone then
      killGroupHard child.pid
      discard <| child.wait
    let out ← readCapped po
    let err ← readCapped pe
    return { exitCode := code, stdout := out, stderr := err, elapsedMs := (← IO.monoMsNow) - t0 }
  finally
    for p in [po, pe] do try IO.FS.removeFile p catch _ => pure ()

/-- Make sure the worker binary exists and is not older than this `prove` binary (Lake rebuilds
`prove` whenever an engine source changes, because `Prove` imports every engine library). -/
def ensureWorker (c : Ctx) : IO Unit := do
  let w := c.workerExe
  let stale ← do
    if !(← w.pathExists) then pure true
    else
      let wt := (← w.metadata).modified
      let pt := (← (← IO.appPath).metadata).modified
      pure (wt < pt)
  if stale then
    let r ← IO.Process.output { cmd := "lake", args := #["build", "prove-worker"], cwd := c.engineRoot }
    unless r.exitCode == 0 do
      throw <| IO.userError s!"could not build prove-worker:\n{r.stdout}{r.stderr}"

/-- The environment every worker runs with. -/
def workerEnv : Array (String × Option String) := #[("LEAN_BACKTRACE", some "0")]

/-- The math package's `LEAN_PATH`, read once per process. -/
initialize mathPathRef : IO.Ref (Option String) ← IO.mkRef none

/-- The math package that grades math items: the engine checkout's `math/`, also for a fixture
course (`--root`), as `lean-kinds.json` comes from the engine checkout. -/
def Ctx.mathRoot (c : Ctx) : FilePath := c.engineRoot / "math"

/-- The search path of the math package (`lake env` inside `math/`, run once per process; AUTHORING
§8.1). A setup problem when Mathlib's compiled files are missing. -/
def mathLeanPath (c : Ctx) : IO String := do
  if let some p ← mathPathRef.get then return p
  let lib := c.mathRoot / ".lake" / "packages" / "mathlib" / ".lake" / "build" / "lib" / "lean"
  unless ← (lib / "Mathlib.olean").pathExists do
    throw <| IO.userError "setup problem: the math package is not set up; run `cd math && lake exe cache get` once (lesson 30-01; about 7 GB)"
  let r ← IO.Process.output { cmd := "lake", args := #["env", "printenv", "LEAN_PATH"], cwd := c.mathRoot }
  unless r.exitCode == 0 do throw <| IO.userError s!"setup problem: `lake env` failed in math/:\n{r.stderr}"
  let p := Common.Text.trim r.stdout
  mathPathRef.set (some p)
  return p

/-- The environment of a worker or grader for a file of package `pkg`: math files see Mathlib
through `LEAN_PATH`; `extra` folders (compiled course modules, §8.3 steps 4 and 7) come after it. -/
def pkgEnv (c : Ctx) (pkg : Package) (extra : Array FilePath := #[]) : IO (Array (String × Option String)) := do
  let base ← match pkg with
    | .core => pure #[]
    | .math => pure #[← mathLeanPath c]
  let sep := if System.Platform.isWindows then ";" else ":"
  let parts := base ++ extra.map (·.toString)
  return if parts.isEmpty then workerEnv else workerEnv.push ("LEAN_PATH", some (sep.intercalate parts.toList))

/-- Run the worker with `args` for a file of package `pkg`. `Prove.dispatch` has already called
`ensureWorker` once for the process, so parallel runs never start concurrent builds. -/
def runWorker (c : Ctx) (pkg : Package) (args : Array String) (timeoutSec : Nat) (extra : Array FilePath := #[]) :
    IO ProcResult := do
  runWithTimeout c.workerExe.toString args none (← pkgEnv c pkg extra) timeoutSec

end Prove
