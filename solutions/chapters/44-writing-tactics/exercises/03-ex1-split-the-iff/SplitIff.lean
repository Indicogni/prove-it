-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SplitIff
Warm-up for lesson 44-03: a tactic `split_iff` that replaces a goal `a ↔ b` by two goals, `a → b`
named `mp` and `b → a` named `mpr`. Can you write it in the shape of `split_and`?
-/
namespace SplitIff
open Lean Meta Elab Tactic

-- >>> GAP s1 (warm-up): the tactic `split_iff`, in the shape of `split_and` from examples/SplitAndHyp.lean.
elab "split_iff" : tactic => withMainContext do
  let goal ← getMainGoal
  let target ← whnf (← goal.getType)
  if target.isAppOfArity ``Iff 2 then
    let a := target.getArg! 0
    let b := target.getArg! 1
    let mp ← mkFreshExprMVar (← mkArrow a b) (userName := `mp)
    let mpr ← mkFreshExprMVar (← mkArrow b a) (userName := `mpr)
    goal.assign (← mkAppM ``Iff.intro #[mp, mpr])
    replaceMainGoal [mp.mvarId!, mpr.mvarId!]
  else
    throwError m!"split_iff: the goal is not an iff:{indentExpr target}"
-- <<< GAP s1

/-- Every proposition is equivalent to itself. -/
theorem iff_self' (p : Prop) : p ↔ p := by
  -- >>> GAP g1 (warm-up): your tactic, then close `mp` and `mpr`.
  split_iff
  · intro h
    exact h
  · intro h
    exact h
  -- <<< GAP g1

/-- The two sides of a conjunction can swap. -/
theorem and_comm_iff (p q : Prop) : p ∧ q ↔ q ∧ p := by
  -- >>> GAP g2 (warm-up): your tactic, then close `mp` and `mpr`.
  split_iff
  · intro h
    exact ⟨h.2, h.1⟩
  · intro h
    exact ⟨h.2, h.1⟩
  -- <<< GAP g2

end SplitIff
