-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# EvalTacticM
`#eval` ran a `MetaM` program in `GoalAsData`. Here it is asked to run a `TacticM` program, one
that reads the main goal. Which part of the stack can `#eval` not supply?
-/
namespace EvalTacticM
open Lean Meta Elab Tactic

#eval show TacticM Unit from do
  let goal ← getMainGoal
  logInfo m!"{goal}"

end EvalTacticM
