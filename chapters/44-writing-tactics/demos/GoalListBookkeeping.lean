-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# GoalListBookkeeping
Tactics that each skip one step of the life cycle. `look_only` reads the main goal and does
nothing else. `assign_only` fills the goal with `True.intro` but never calls `replaceMainGoal`.
`split_forget` fills a goal with a term that holds two new holes, and never lists them. Which
of them leave Lean with work to report?
-/
namespace GoalListBookkeeping
open Lean Meta Elab Tactic

/-- Read the main goal; change nothing. -/
elab "look_only" : tactic => do
  let _goal ← getMainGoal

/-- Fill the main goal, and leave the goal list as it was. -/
elab "assign_only" : tactic => do
  let goal ← getMainGoal
  goal.assign (mkConst ``True.intro)

/--
error: unsolved goals
⊢ True
-/
#guard_msgs in
example : True := by
  look_only

#guard_msgs in
example : True := by
  assign_only

/-- Split a conjunction into two new holes, and never put them on the goal list. -/
elab "split_forget" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← whnf (← goal.getType)
  let left ← mkFreshExprMVar (target.getArg! 0) (userName := `left)
  let right ← mkFreshExprMVar (target.getArg! 1) (userName := `right)
  goal.assign (← mkAppM ``And.intro #[left, right])

-- A second tactic after `assign_only`: is the filled goal still there for it?
/-- error: No goals to be solved -/
#guard_msgs in
example : True := by
  assign_only
  exact True.intro

-- The two new holes of `split_forget`: can a later tactic reach them?
/-- error: No goals to be solved -/
#guard_msgs in
example : True ∧ True := by
  split_forget
  exact True.intro

-- The same tactic alone: the two holes stay empty in the finished term.
/-- error: (kernel) declaration has metavariables 'GoalListBookkeeping.forgot' -/
#guard_msgs in
theorem forgot : True ∧ True := by
  split_forget

end GoalListBookkeeping
