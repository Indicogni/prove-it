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
# PositivityReadsShape
Lesson 31-03: `positivity` on nine goals of the form `0 < e`. Six come with a fact about the
variable, two with none, and the last pairs the fact `2 < x` with the difference `x - 1`. Which
facts can it use, and for which shapes?
-/
namespace PositivityReadsShape

theorem sq_add_one_pos (x : ℝ) : 0 < x ^ 2 + 1 := by
  positivity

theorem half_pos (x : ℝ) (hx : 0 < x) : 0 < x / 2 := by
  positivity

theorem sub_one_pos (x : ℝ) (h : 1 < x) : 0 < x - 1 := by
  positivity

theorem pos_of_two_lt (x : ℝ) (h : 2 < x) : 0 < x := by
  positivity

theorem pos_of_three_le (x : ℝ) (h : 3 ≤ x) : 0 < x := by
  positivity

theorem sq_pos_of_ne (x : ℝ) (h : x ≠ 0) : 0 < x ^ 2 := by
  positivity

theorem sub_one_pos' (x : ℝ) : 0 < x - 1 := by
  positivity

theorem sq_pos' (x : ℝ) : 0 < x ^ 2 := by
  positivity

theorem sub_one_pos_of_two_lt (x : ℝ) (h : 2 < x) : 0 < x - 1 := by
  positivity

end PositivityReadsShape
