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
# LinarithIsLinear
Lesson 31-03: `linarith` on two inequalities about real numbers, the second with a square in it.
-/
namespace LinarithIsLinear

theorem mean_le_hi (a b : ℝ) (h : a ≤ b) : (a + b) / 2 ≤ b := by
  linarith

theorem sq_nonneg' (x : ℝ) : 0 ≤ x ^ 2 := by
  linarith

end LinarithIsLinear
