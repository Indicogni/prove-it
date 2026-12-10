-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Env
Loading the two `.olean` files of a scratch workspace in the clean process (AUTHORING §8.3
step 6): `importModules (loadExts := false)`, initializer execution never enabled. Ported from
the R5 prototype grader and checked in the Phase 0 spike. Owner: GRADE builder.
-/

namespace Grade
open Lean Common

/-- Search path: the toolchain's library first, then `LEAN_PATH` (the math package), then the
workspace and the request's extra entries. Lean finds a module through the first entry that holds
its root package (`Init`, `Std`, `Lean`, …), so no file in the workspace can stand in for a
toolchain module (red-team round 3: learner code wrote `Std/Evil.olean` there, and the workspace
came first). -/
def setSearchPath (req : GradeRequest) : IO Unit := do
  let sys ← getBuiltinSearchPath (← findSysroot)
  let env ← addSearchPathFromEnv []
  let extra : List System.FilePath := ([req.wsDir] ++ req.searchPath.toList).map System.FilePath.mk
  searchPathRef.set (sys ++ env ++ extra)

/-- Read the `.olean` files of `imports` and their closure once. A second `importModules` of
`import Mathlib` in the same process cannot map the files again at their base address and copies
them into memory (about 5 GB each: Phase 5 measured a 22 GB peak for four environments). -/
def importBase (imports : Array Import) : IO ImportState := withImporting do
  return (← (importModulesCore imports).run).2

/-- The environment of `imports` on top of `base`, without environment extensions; modules
`base` already holds are shared, not read again. -/
def finalizeOn (base : ImportState) (imports : Array Import) : IO Environment := withImporting do
  let (_, s) ← (importModulesCore imports).run base
  finalizeImport s imports {} (leakEnv := false) (loadExts := false)

/-- Load one module without its environment extensions, on top of `base`. -/
def loadModule (base : ImportState) (m : Name) : IO Environment :=
  finalizeOn base #[{ module := m }]

/-- Why the graded module cannot be loaded as the course's: `Challenge` or `Graded` would be read
from outside the workspace, or an import of the graded module is not a module of the toolchain
(or, for math items, of the math package): it is missing there, or Lean would read it from the
workspace, where only learner code can have put it. Its transitive imports are then the
toolchain's own, found through the toolchain's root packages first. `none` when the modules can be
loaded as they are. -/
def loadProblem? (req : GradeRequest) : IO (Option String) := do
  let ws := (System.FilePath.mk req.wsDir).normalize
  let inWs := fun (p : System.FilePath) => p.normalize.toString.startsWith (ws.toString ++ System.FilePath.pathSeparator.toString)
  for m in [req.challengeModule, req.gradedModule] ++ (if req.hiddenRefModule.isEmpty then [] else [req.hiddenRefModule]) do
    let p ← findOLean m.toName
    unless p.parent.map (·.normalize) == some ws do
      return some s!"the grader would read `{m}` from another folder of Lean's search path (`LEAN_PATH`) instead of its workspace: a file named `{m}.olean` was put there; remove it"
  let (md, _) ← readModuleData (ws / s!"{req.gradedModule}.olean")
  for i in md.imports do
    let p? ← try some <$> findOLean i.module catch _ => pure none
    -- a course module compiled into the workspace before learner code ran (`libModules`, pinned
    -- by the CLI) is the one exception
    let ok ← match p? with
      | some p => pure ((!inWs p || req.libModules.contains i.module.toString) && (← p.pathExists))
      | none => pure false
    unless ok do
      return some s!"the compiled file imports `{i.module}`, which is not a module of Lean's library: code in your file wrote it, or rewrote the compiled file, while it was checked (an `#eval` or `#guard` that does `IO`); remove that code"
  return none

def loadCtx (req : GradeRequest) : IO GradeCtx := do
  setSearchPath req
  let cm := req.challengeModule.toName
  let gm := req.gradedModule.toName
  -- the graded module's imports are read once; the challenge, the graded module, `HiddenRef` and
  -- check 6's import environment are each finalized on top of them
  let (md, _) ← readModuleData (System.FilePath.mk req.wsDir / s!"{req.gradedModule}.olean")
  let importBase ← importBase md.imports
  let challenge ← loadModule importBase cm
  let graded ← loadModule importBase gm
  let some challengeIdx := challenge.getModuleIdx? cm
    | throw <| IO.userError s!"module {cm} not found in {req.wsDir}"
  let some gradedIdx := graded.getModuleIdx? gm
    | throw <| IO.userError s!"module {gm} not found in {req.wsDir}"
  let challengeOut ← liftExceptStr "challenge worker output" (← WorkerOutput.load req.challengeOut)
  let gradedOut ← liftExceptStr "graded worker output" (← WorkerOutput.load req.gradedOut)
  let hiddenRef ← if req.hiddenRefModule.isEmpty then pure none else do
    let rm := req.hiddenRefModule.toName
    let env ← loadModule importBase rm
    let some idx := env.getModuleIdx? rm | throw <| IO.userError s!"module {rm} not found in {req.wsDir}"
    let out ← liftExceptStr "hidden reference worker output"
      (← WorkerOutput.load (System.FilePath.mk req.wsDir / s!"{req.hiddenRefModule}.worker.json"))
    pure (some (env, idx, out))
  return { req, challenge, graded, challengeIdx, gradedIdx, challengeOut, gradedOut, hiddenRef, importBase }

end Grade
