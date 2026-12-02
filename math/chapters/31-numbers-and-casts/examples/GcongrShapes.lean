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
# GcongrShapes
Lesson 31-05: an inequality whose two sides hold the same parts in different places,
`c * a ≤ b * c`. `gcongr` pairs the parts by position. What has to happen to the goal before it
pairs `a` with `b` and `c` with `c`? The second proof makes the same change by naming a position
instead of the arguments of the rewrite.
-/
namespace GcongrShapes

/-- Scaling `a ≤ b` by a factor that is not negative, written with the factor on both ends. -/
theorem scaled (a b c : ℝ) (h : a ≤ b) (hc : 0 ≤ c) : c * a ≤ b * c := by
  rw [mul_comm b c] -- @at m1
  gcongr -- @at m2

/-- The same statement; the rewrite names which product to turn round. -/
theorem scaled' (a b c : ℝ) (h : a ≤ b) (hc : 0 ≤ c) : c * a ≤ b * c := by
  nth_rw 2 [mul_comm] -- @at p1
  gcongr -- @at p2

end GcongrShapes
