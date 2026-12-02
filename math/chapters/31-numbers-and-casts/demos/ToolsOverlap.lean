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
# ToolsOverlap
Lesson 31-03: four goals, each handed to more than one tool: the square of a sum, the tenths
over the real numbers, a bound on natural numbers, and a square that is at least zero. Which of
these proofs does Lean accept?
-/
namespace ToolsOverlap

theorem square_of_sum_by_ring (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  ring

theorem square_of_sum_by_linarith (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  linarith

theorem tenths_by_norm_num : (0.1 + 0.2 : ℝ) = 0.3 := by
  norm_num

theorem tenths_by_ring : (0.1 + 0.2 : ℝ) = 0.3 := by
  ring

theorem tenths_by_linarith : (0.1 + 0.2 : ℝ) = 0.3 := by
  linarith

theorem le_add_one_by_omega (a b : ℕ) (h : a ≤ b) : a ≤ b + 1 := by
  omega

theorem le_add_one_by_linarith (a b : ℕ) (h : a ≤ b) : a ≤ b + 1 := by
  linarith

theorem sq_nonneg_by_positivity (x : ℝ) : 0 ≤ x ^ 2 := by
  positivity

end ToolsOverlap
