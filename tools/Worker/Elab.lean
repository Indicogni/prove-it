-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Worker.Options
/-!
# Worker.Elab
Elaborate one file in-process with info trees enabled, as module `moduleName`, and optionally
write its environment to an `.olean` (AUTHORING §8.3 step 5). Ported from the R5 extractor and
checked in the Phase 0 spike: `writeModule` produces a file that a fresh process loads with
`importModules (loadExts := false)`, and an `initialize` in the elaborated file does not run.
Owner: WORKER builder.
-/

namespace Worker
open Lean Elab

structure ElabResult where
  input : String
  inputCtx : Parser.InputContext
  /-- The header parsed and every import was found. -/
  headerOk : Bool
  imports : Array Name
  env : Environment
  messages : MessageLog
  trees : Array InfoTree
  elapsedMs : Nat

/-- Elaborate `path` as module `moduleName`. Must run in a process that called
`enableInitializersExecution` (done by `Worker.run`), never in the grading process. -/
def elabFile (path : System.FilePath) (moduleName : Name) (opts : Options) : IO ElabResult := do
  let t0 ← IO.monoMsNow
  let input ← IO.FS.readFile path
  let inputCtx := Parser.mkInputContext input path.toString
  let (header, parserState, messages) ← Parser.parseHeader inputCtx
  let (env, messages) ← processHeader header opts messages inputCtx (mainModule := moduleName)
  let headerOk := !messages.hasErrors
  let env := env.setMainModule moduleName
  let imports := (env.header.imports.map (·.module)).toList.eraseDups.toArray
  let cmdState := { Command.mkState env messages opts with infoState.enabled := true }
  let s ← IO.processCommands inputCtx parserState cmdState
  let t1 ← IO.monoMsNow
  -- `processCommands` returns only the commands' messages; the header's (a missing import) come first
  return { input, inputCtx, headerOk, imports, env := s.commandState.env,
           messages := messages ++ s.commandState.messages,
           trees := s.commandState.infoState.trees.toArray, elapsedMs := t1 - t0 }

/-- Write the elaborated environment as an `.olean` (non-module files: one file). -/
def writeOlean (env : Environment) (path : System.FilePath) : IO Unit := do
  if let some dir := path.parent then IO.FS.createDirAll dir
  writeModule env path

end Worker
