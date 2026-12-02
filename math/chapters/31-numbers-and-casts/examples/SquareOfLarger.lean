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
# SquareOfLarger
Lesson 31-04: the larger of two numbers that are not negative has the larger square. `linarith`
cannot see a product of two variables; can `nlinarith`, and which facts does it multiply? Then a
square of a sum, with the square of a difference put in the context first: which tool does the
rest need?
-/
namespace SquareOfLarger

/-- If `0 ≤ a ≤ b`, then `a * a ≤ b * b`. -/
theorem mul_self_le_of_le (a b : ℝ) (ha : 0 ≤ a) (hab : a ≤ b) : a * a ≤ b * b := by
  nlinarith -- @at n1

/-- The square of a sum is at most twice the sum of the squares. -/
theorem sq_add_le (a b : ℝ) : (a + b) ^ 2 ≤ 2 * (a ^ 2 + b ^ 2) := by
  have hsq := sq_nonneg (a - b) -- @at h1
  linarith -- @at h2

/-- Witness: the theorem applied at `a := 1` and `b := 2`. -/
theorem mul_self_le_of_le_witness : (1 : ℝ) * 1 ≤ 2 * 2 :=
  mul_self_le_of_le 1 2 (by norm_num) (by norm_num)

end SquareOfLarger
