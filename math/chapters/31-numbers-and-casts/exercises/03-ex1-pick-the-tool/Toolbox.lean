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
# Toolbox
Warm-up for lesson 31-03. A worked proof, `square_of_sum`, is supplied as a model: one tactic
closes a polynomial identity. Four more statements about real numbers follow, each closed by one
tactic. Pick the tool by the shape of the goal. The last theorem applies `mean_le_upper` once, to
show that its hypothesis can hold.
-/
namespace Toolbox

/-- A model to adapt: the square of a sum, multiplied out. -/
theorem square_of_sum (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  ring

/-- The square of a difference, multiplied out. -/
theorem square_of_diff (a b : ℝ) : (a - b) ^ 2 = a ^ 2 - 2 * a * b + b ^ 2 := by
  -- >>> GAP g1 (warm-up): close it with one tactic.
  sorry -- GAP
  -- <<< GAP g1

/-- The mean of `a` and `b` is at most the larger one, `b`. -/
theorem mean_le_upper (a b : ℝ) (h : a ≤ b) : (a + b) / 2 ≤ b := by
  -- >>> GAP g2 (warm-up): close it with one tactic.
  sorry -- GAP
  -- <<< GAP g2

/-- Two squares plus one is positive, whatever `a` and `b` are. -/
theorem sum_sq_add_one_pos (a b : ℝ) : 0 < a ^ 2 + b ^ 2 + 1 := by
  -- >>> GAP g3 (warm-up): close it with one tactic.
  sorry -- GAP
  -- <<< GAP g3

/-- The tenths, in the real numbers: `0.1 + 0.2` is `0.3`. -/
theorem tenths : (0.1 + 0.2 : ℝ) = 0.3 := by
  -- >>> GAP g4 (warm-up): close it with one tactic.
  sorry -- GAP
  -- <<< GAP g4

/-- `mean_le_upper` applied at `0` and `1`. -/
theorem mean_le_upper_witness : ((0 : ℝ) + 1) / 2 ≤ 1 :=
  mean_le_upper 0 1 (by norm_num)

end Toolbox
