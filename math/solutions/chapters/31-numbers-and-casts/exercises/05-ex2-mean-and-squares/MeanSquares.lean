-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.Qify
import Mathlib.Tactic.Lift
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NthRewrite

/-!
# MeanSquares
Core for lesson 31-05. Three statements, no proofs: the two-square inequality in the form "the product is at most the
square of the mean", a three-variable relative of it, and the latency budget with one request of
overhead added on both sides. `budget_scale` is applied once at the end, to show that its
hypotheses can hold together.
-/
namespace MeanSquares

/-- The product of two real numbers is at most the square of their mean. -/
theorem mean_sq (a b : ℝ) : a * b ≤ ((a + b) / 2) ^ 2 := by
  -- >>> GAP g1 (core): a blank proof.
  nlinarith [sq_nonneg (a - b)]
  -- <<< GAP g1

/-- The sum of the three pairwise products is at most the sum of the three squares. -/
theorem three_squares (a b c : ℝ) : a * b + b * c + c * a ≤ a ^ 2 + b ^ 2 + c ^ 2 := by
  -- >>> GAP g2 (core): a blank proof.
  nlinarith [sq_nonneg (a - b), sq_nonneg (b - c), sq_nonneg (c - a)]
  -- <<< GAP g2

/-- `n` requests of `t` milliseconds, plus 1 ms of overhead, stay within `n` budgets plus 1 ms;
`n` is a count. -/
theorem budget_scale (n : ℕ) (t b : ℝ) (h : t ≤ b) : (n : ℝ) * t + 1 ≤ n * b + 1 := by
  -- >>> GAP g3 (core): a blank proof.
  gcongr
  -- <<< GAP g3

/-- `budget_scale` applied to 3 requests of 2 ms against a budget of 5 ms. -/
theorem budget_scale_witness : ((3 : ℕ) : ℝ) * 2 + 1 ≤ ((3 : ℕ) : ℝ) * 5 + 1 :=
  budget_scale 3 2 5 (by norm_num)

end MeanSquares
