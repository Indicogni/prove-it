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
# TerritoryBorders
Lesson 31-03: goals near the borders of the territories in figure I98. `norm_num` on the square
of a sum, and on a goal that is its own hypothesis; `norm_num` and `ring` on `0 ≤ x ^ 2`; and
the two-square inequality, `2 * a * b ≤ a ^ 2 + b ^ 2`, handed to each of `ring`, `linarith`, `norm_num`,
`positivity` and `omega`. Which of these proofs does Lean accept?
-/
namespace TerritoryBorders

theorem square_of_sum_by_norm_num (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  norm_num

theorem uses_h_by_norm_num (x : ℝ) (h : 0 < x) : 0 < x := by
  norm_num

theorem sq_nonneg_by_norm_num (x : ℝ) : 0 ≤ x ^ 2 := by
  norm_num

theorem sq_nonneg_by_ring (x : ℝ) : 0 ≤ x ^ 2 := by
  ring

theorem am_gm_by_ring (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  ring

theorem am_gm_by_linarith (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  linarith

theorem am_gm_by_norm_num (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  norm_num

theorem am_gm_by_positivity (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  positivity

theorem am_gm_by_omega (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  omega

end TerritoryBorders
