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
# GcongrSideGoal
Lesson 31-05: `gcongr` on two inequalities obtained by "doing the same thing to both sides":
multiplying by `c` and squaring. What does it ask for?
-/
namespace GcongrSideGoal

theorem mul_le_mul_right' (a b c : ℝ) (h : a ≤ b) : a * c ≤ b * c := by
  gcongr

theorem sq_le_sq'' (x y : ℝ) (h : x ≤ y) : x ^ 2 ≤ y ^ 2 := by
  gcongr

theorem mul_le_mul_right'' (a b c : ℝ) (h : a ≤ b) (hc : 0 ≤ c) : a * c ≤ b * c := by
  gcongr

end GcongrSideGoal
