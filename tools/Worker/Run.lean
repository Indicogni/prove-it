-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Options
import Worker.Elab
import Worker.Messages
import Worker.Decls
import Worker.States
import Worker.Tactics
import Worker.Constructs
import Worker.Evals
import Worker.Info
import Worker.EvalGuard
import Worker.Predict
/-!
# Worker.Run
The elaboration mode of `prove-worker`: elaborate one file, optionally write its `.olean`, and
write one `WorkerOutput` JSON document (AUTHORING §8.1, §8.4). Every collector is implemented,
so `incomplete` is always empty; the field stays for a later stub.
Owner: WORKER builder.
-/

namespace Worker
open Lean Elab Common

/-- Elaborate per `a` and write the JSON. Exit code 0 when the document was written (whatever
the file's errors), 2 on a worker failure. -/
unsafe def run (a : WorkerArgs) : IO UInt32 := do
  let path : System.FilePath := a.file
  let modName : Name := (a.moduleName.getD ((path.fileStem).getD "Main")).toName
  -- the CLI sets LEAN_BACKTRACE=0 (§8.1); say so when it is missing, the normaliser is the backstop
  if (← IO.getEnv "LEAN_BACKTRACE") != some "0" then
    IO.eprintln "prove-worker: LEAN_BACKTRACE is not 0; a panic may print a native backtrace"
  initSearchPath (← findSysroot)
  enableInitializersExecution
  if a.denyIO || a.skipIO then installEvalGuard a.learnerEnd (strict := a.denyIO)
  if a.learnerEnd > 0 then installAppendedGuard a.learnerEnd
  let opts := fixedOptions a.heartbeats
  let norm : Normalize.Context := { root := a.root, ws := path.parent.map toString }
  let r ← elabFile path modName opts
  let fileMap := r.inputCtx.fileMap
  let cmds := indexCommands r.trees
  let messages ← collectMessages r.messages a.learnerEnd norm
  let decls ← collectDecls r.env opts a.learnerEnd norm messages
  let tactics ← collectTactics r.env cmds r.input fileMap a.learnerEnd
  let syntaxNodes := collectSyntaxNodes r.env cmds fileMap a.learnerEnd
  let constants := collectConstants r.env cmds fileMap a.learnerEnd
  let steps ← if a.states || a.predict.isSome then collectSteps r.trees r.input fileMap a.learnerEnd norm messages else pure #[]
  let evals := collectEvals cmds messages r.input fileMap a.learnerEnd
  let predictions ← match a.predict with
    | some m => collectPredictions r.trees fileMap norm steps (← loadPredictModel m)
    | none => pure #[]
  if let some o := a.olean then
    if r.headerOk then writeOlean r.env o
  let out : WorkerOutput := {
    v := workerSchemaVersion, file := a.file, moduleName := modName.toString,
    toolchain := Lean.githash, learnerEndLine := a.learnerEnd,
    imports := r.imports.map toString, headerOk := r.headerOk, messages, decls, tactics,
    syntaxNodes, constants, steps, evals, predictions,
    olean := if r.headerOk then a.olean else none,
    heartbeats := a.heartbeats, elapsedMs := r.elapsedMs, peakKb := ← peakRssKb, incomplete := #[] }
  out.write a.out
  return 0

end Worker
