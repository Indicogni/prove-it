-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
import Grade.Env
import Grade.Imports
import Grade.Replay
import Grade.Statement
import Grade.DefBody
import Grade.Axioms
import Grade.Forbid
import Grade.Vocabulary
import Grade.Hypotheses
import Grade.Witness
import Grade.Mutation
/-!
# Grade.Cli
The grading mode of `prove-worker` (`prove-worker --grade <request.json> --out <report.json>`),
a clean process (AUTHORING §8.3 step 6): it never enables initializer execution and loads both
`.olean` files with `loadExts := false`. It runs the requested clean-stage checks in order and
writes a `GradeReport`; an exception inside a check becomes a failing finding of that check.
Exit code 0 when the report was written, 2 otherwise. `prove --grade` runs the same function
from the `prove` binary itself (`Prove.gradeClean`).
Owner: GRADE builder.
-/

namespace Grade
open Lean Common

/-- The clean-stage check for an id. Text- and CLI-stage checks never come here. -/
def checkFor : CheckId → Check
  | .imports => checkImports
  | .kernelReplay => checkReplay
  | .statementLock => checkStatements
  | .definitionBodies => checkDefBodies
  | .axioms => checkAxioms
  | .forbiddenConstants => checkForbidden
  | .vocabulary => checkVocabulary
  | .hypothesesUsed => checkHypotheses
  | .witnesses => checkWitnesses
  | .kills => checkKills
  | .hiddenChecks => checkHidden
  | .mutation => checkMutation
  | c => fun _ => return #[Finding.mk' c .fail
      s!"engine bug: check {c.slug} runs in the CLI (stage {c.stage}), not in the grading process"]

def runGrade (a : GradeArgs) : IO UInt32 := do
  let t0 ← IO.monoMsNow
  let req ← liftExceptStr "grade request" (← GradeRequest.load a.request)
  setSearchPath req
  let emit := fun (report : GradeReport) => do
    -- `--out -`: the report goes to standard output, where only the CLI that started this process
    -- reads it (red-team round 2: a report file in the workspace can be rewritten by learner code)
    if a.out == "-" then IO.println (toJson report).compress else report.write a.out
  -- nothing is imported until both modules and the graded module's imports are the course's
  if let some why ← loadProblem? req then
    emit { v := gradeSchemaVersion, itemId := req.itemId, axioms := #[],
           findings := #[Finding.mk' .imports .fail why], elapsedMs := (← IO.monoMsNow) - t0 }
    return 0
  let ctx ← loadCtx req
  let mut findings := #[]
  for c in req.checks do
    -- an exception inside one check fails that check (closed) and keeps the others' findings
    findings := findings ++ (← try checkFor c ctx catch e =>
      pure #[Finding.mk' c .fail s!"engine error in check {c.slug}: {oneLine (toString e)}"])
  let uses ← if req.liveConstants then (try liveUses ctx catch _ => pure #[]) else pure #[]
  let report : GradeReport := { v := gradeSchemaVersion, itemId := req.itemId, findings, uses,
                                axioms := axiomRows ctx, elapsedMs := (← IO.monoMsNow) - t0,
                                peakKb := ← peakRssKb }
  emit report
  return 0

end Grade
