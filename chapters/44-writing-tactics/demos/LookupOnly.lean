-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# LookupOnly
`hyp` from `examples/SplitAndHyp.lean`, run after `intro` on two goals that need a hypothesis
applied to another. A search that only introduces, splits and looks up: how far does it get?
-/
namespace LookupOnly
open Lean Meta Elab Tactic

/-- Close the main goal with a hypothesis whose type is the goal, up to unfolding. -/
elab "hyp" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← goal.getType
  let found ← (← getLCtx).findDeclM? fun decl => do
    if decl.isImplementationDetail then return none
    if ← isDefEq decl.type target then return some decl.toExpr else return none
  match found with
  | some proof =>
    goal.assign proof
    replaceMainGoal []
  | none => throwError m!"hyp: no hypothesis has type{indentExpr target}"

-- Modus ponens: provable from the rules of `→` alone.
/--
error: hyp: no hypothesis has type
  q
-/
#guard_msgs in
example (p q : Prop) : (p → q) → p → q := by
  intro hpq hp
  hyp

-- Peirce's law.
/--
error: hyp: no hypothesis has type
  p
-/
#guard_msgs in
example (p q : Prop) : ((p → q) → p) → p := by
  intro h
  hyp

end LookupOnly
