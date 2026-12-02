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
# GuardsAtZero
Lesson 31-04: three laws of division read at a zero divisor, over the real numbers. `add_div`
has no guard, `div_self` and `div_mul_cancel₀` have one. What does each law say when the divisor
is `0`?
-/
namespace GuardsAtZero

theorem add_div_at_zero (a b : ℝ) : (a + b) / 0 = a / 0 + b / 0 := by
  simp

theorem div_self_false_at_zero : ¬ ((0 : ℝ) / 0 = 1) := by
  norm_num

theorem div_mul_cancel_false_at_zero : ¬ ((1 : ℝ) / 0 * 0 = 1) := by
  norm_num

end GuardsAtZero
