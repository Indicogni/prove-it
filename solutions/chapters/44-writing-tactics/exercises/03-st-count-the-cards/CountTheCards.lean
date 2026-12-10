-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# CountTheCards
Read-the-state item 44-03-st. `split_and` and `hyp` are the tactics of lesson 44-03. A teammate
split the goal twice (anchors `r1` and `r2`) and stopped. Read the goal list after each split:
how many goals, in what order, under which names? Then finish the proof.
-/
namespace CountTheCards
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

/-- Replace a goal `A ∧ B` by the goals `A` (named `left`) and `B` (named `right`). -/
elab "split_and" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← whnf (← goal.getType)
  if target.isAppOfArity ``And 2 then
    let left ← mkFreshExprMVar (target.getArg! 0) (userName := `left)
    let right ← mkFreshExprMVar (target.getArg! 1) (userName := `right)
    goal.assign (← mkAppM ``And.intro #[left, right])
    replaceMainGoal [left.mvarId!, right.mvarId!]
  else
    throwError m!"split_and: the goal is not a conjunction:{indentExpr target}"

/-- Three hypotheses, regrouped. After the second split, which goal is first, and how many
goals share a name? -/
theorem regroup (p q r : Prop) (hp : p) (hq : q) (hr : r) : (q ∧ r) ∧ p := by
  split_and -- @at r1
  split_and -- @at r2
  -- >>> GAP g1 (read-state): close every goal that is left, one `hyp` per goal.
  · hyp
  · hyp
  · hyp
  -- <<< GAP g1

/-- `regroup` applies: its hypotheses can all be met. -/
theorem regroup_witness : (True ∧ True) ∧ True :=
  regroup True True True True.intro True.intro True.intro

end CountTheCards
