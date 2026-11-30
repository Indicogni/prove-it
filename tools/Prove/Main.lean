-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Common
import Worker
import Grade
import Prove
/-!
# Prove.Main
Entry point of `prove` (`lake exe prove`, the shims `prove`, `prove.ps1`, `prove.cmd`). It imports
every engine library so that Lake relinks `prove` whenever any engine source changes; that keeps
`Prove.ensureWorker`'s "worker older than prove" rule sound. `prove --grade` is the clean grading
mode (the same `Grade.runGrade` as `prove-worker --grade`). Owner: CLI builder.
-/

open Common Prove

def main (argv : List String) : IO UInt32 := do
  -- the clean grading process (§8.3 step 6), started by `Prove.gradeClean` from this very binary
  -- (on Linux through `/proc/<pid>/exe`, which learner code cannot replace, red-team round 2)
  if let "--grade" :: _ := argv then
    match WorkerCommand.parse argv with
    | .ok (.grade g) =>
      try return ← Grade.runGrade g
      catch e => IO.eprintln s!"prove --grade: {e}"; return exitSetup
    | _ => IO.eprintln "usage: prove --grade <request.json> --out <report.json|->"; return exitSetup
  try
    let c ← Ctx.make argv
    dispatch c
  catch e =>
    let msg := toString e
    IO.eprintln (if msg.startsWith "not implemented yet" || msg.startsWith "usage:" ||
                    msg.startsWith "course problem" then msg else s!"setup problem: {msg}")
    return exitSetup
