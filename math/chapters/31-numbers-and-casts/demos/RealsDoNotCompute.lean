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
# RealsDoNotCompute
Lesson 31-01: three moves that prove `2 + 2 = 4` about natural numbers (`decide`, `rfl`,
`simp`; `simp` also about integers), tried on real numbers.
-/
namespace RealsDoNotCompute

example : (2 : ℕ) + 2 = 4 := by decide

example : (2 : ℕ) + 2 = 4 := by rfl

example : (2 : ℕ) + 2 = 4 := by simp

example : (2 : ℤ) + 2 = 4 := by simp

example : (2 : ℝ) + 2 = 4 := by decide

example : (2 : ℝ) + 2 = 4 := by rfl

example : (2 : ℝ) + 2 = 4 := by simp

end RealsDoNotCompute
