-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# CheckBeforeAssign
The tactic of `AssignUnchecked`, with a check before `assign`: ask `isDefEq` whether the
proof's type is the goal, and stop with a message if not. Where is the error reported now?
-/
namespace CheckBeforeAssign
open Lean Meta Elab Tactic

/-- Fill the main goal with `True.intro`, after checking that the goal is `True`. -/
elab "close_with_trivial" : tactic => withMainContext do
  let goal ← getMainGoal
  let proof := mkConst ``True.intro
  let target ← goal.getType
  if ← isDefEq (← inferType proof) target then
    goal.assign proof
    replaceMainGoal []
  else
    throwError m!"close_with_trivial: True.intro proves True, but the goal is{indentExpr target}"

/--
error: close_with_trivial: True.intro proves True, but the goal is
  p
-/
#guard_msgs in
example (p : Prop) (hp : p) : p := by
  close_with_trivial

end CheckBeforeAssign
