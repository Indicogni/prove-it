-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SplitAndHyp
Two tactics written as `TacticM` programs. `hyp` closes the main goal with a hypothesis of the
same type. `split_and` replaces a goal `A ∧ B` by two new goals, `A` and `B`, and fills the old
one with `And.intro` of the two new holes. The proof at the end uses both: how many goals are
open after `split_and`, and what are they called?
-/
namespace SplitAndHyp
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

/-- Both tactics at work: split the goal, then close each half from the hypotheses. -/
theorem pair_swap (p q : Prop) (hp : p) (hq : q) : q ∧ p := by
  split_and -- @at s1
  · hyp -- @at s2
  · hyp -- @at s3

end SplitAndHyp
