-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Worker
import Grade
/-!
# Worker.Main
Entry point of `prove-worker` (AUTHORING §8.1). Two modes, one per process:

* `prove-worker <file.lean> --out <json> [options]`: elaborate one file (`Worker.run`);
* `prove-worker --grade <request.json> --out <report.json>`: the clean grading process
  (`Grade.runGrade`), which never enables initializer execution.

The command line is `Common.WorkerCommand` (frozen). Owner: WORKER builder; the `--grade` branch
is a one-line hand-off that stays as it is.
-/

open Common

unsafe def main (args : List String) : IO UInt32 := do
  match WorkerCommand.parse args with
  | .error e => IO.eprintln s!"prove-worker: {e}"; return exitSetup
  | .ok cmd =>
    try
      match cmd with
      | .elab a => Worker.run a
      | .grade g => Grade.runGrade g
    catch e =>
      IO.eprintln s!"prove-worker: {e}"
      return exitSetup
