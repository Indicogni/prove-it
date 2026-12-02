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
# NormNumNumerals
Lesson 31-03, and the `:::preview` of 31-01: `norm_num` on arithmetic with real numerals,
including `0.1 + 0.2 = 0.3`.
-/
namespace NormNumNumerals

theorem two_add_two : (2 : ℝ) + 2 = 4 := by
  norm_num

theorem tenths : (0.1 + 0.2 : ℝ) = 0.3 := by
  norm_num

theorem thirds : (1 / 3 : ℝ) + 1 / 6 = 1 / 2 := by
  norm_num

theorem seven_halves : (7 : ℝ) / 2 = 3.5 := by
  norm_num

theorem neg_one : (2 : ℝ) - 3 = -1 := by
  norm_num

end NormNumNumerals
