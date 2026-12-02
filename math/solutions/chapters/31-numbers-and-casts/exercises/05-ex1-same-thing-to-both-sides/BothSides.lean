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
# BothSides
Warm-up for lesson 31-05. Two worked proofs are supplied: `add_both` adds the same number to both
sides of an inequality with `gcongr`, and `x_eq_three` combines two equations with
`linear_combination`. Adapt them: multiply both sides, square both sides, combine the same two
equations differently, and multiply an equation by an expression. Each theorem is applied once at
the end, to show that its hypotheses can hold together.
-/
namespace BothSides

/-- A model to adapt: adding `c` to both sides keeps `a ≤ b`. -/
theorem add_both (a b c : ℝ) (h : a ≤ b) : a + c ≤ b + c := by
  gcongr

/-- A model to adapt: half the sum of the two equations is `x = 3`. -/
theorem x_eq_three (x y : ℝ) (h1 : x + y = 5) (h2 : x - y = 1) : x = 3 := by
  linear_combination (h1 + h2) / 2

/-- Multiplying both sides by `c`, which is not negative. -/
theorem mul_both (a b c : ℝ) (h : a ≤ b) (hc : 0 ≤ c) : a * c ≤ b * c := by
  -- >>> GAP g1 (warm-up): the move of `add_both`; read what it needs about `c`.
  gcongr
  -- <<< GAP g1

/-- Squaring both sides, when the smaller side is not negative. -/
theorem square_both (x y : ℝ) (hx : 0 ≤ x) (h : x ≤ y) : x ^ 2 ≤ y ^ 2 := by
  -- >>> GAP g2 (warm-up): the same move, on a square.
  gcongr
  -- <<< GAP g2

/-- The same two equations give the other unknown. -/
theorem y_eq_two (x y : ℝ) (h1 : x + y = 5) (h2 : x - y = 1) : y = 2 := by
  -- >>> GAP g3 (warm-up): the model of `x_eq_three`, with other coefficients.
  linear_combination (h1 - h2) / 2
  -- <<< GAP g3

/-- If two numbers differ by 1, the difference of their squares is their sum. -/
theorem sq_sub_sq_of_sub_eq_one (a b : ℝ) (h : a - b = 1) : a ^ 2 - b ^ 2 = a + b := by
  -- >>> GAP g4 (warm-up): one hypothesis, times a coefficient that is an expression.
  linear_combination (a + b) * h
  -- <<< GAP g4

/-- `mul_both` applied to `1 ≤ 3` and the factor 2. -/
theorem mul_both_witness : (1 : ℝ) * 2 ≤ 3 * 2 :=
  mul_both 1 3 2 (by norm_num) (by norm_num)

/-- `square_both` applied to `1 ≤ 3`. -/
theorem square_both_witness : (1 : ℝ) ^ 2 ≤ 3 ^ 2 :=
  square_both 1 3 (by norm_num) (by norm_num)

/-- `y_eq_two` applied to `x = 3`, `y = 2`, which satisfy both equations. -/
theorem y_eq_two_witness : (2 : ℝ) = 2 :=
  y_eq_two 3 2 (by norm_num) (by norm_num)

/-- `sq_sub_sq_of_sub_eq_one` applied to 3 and 2. -/
theorem sq_sub_sq_of_sub_eq_one_witness : (3 : ℝ) ^ 2 - 2 ^ 2 = 3 + 2 :=
  sq_sub_sq_of_sub_eq_one 3 2 (by norm_num)

end BothSides
