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
# AmGmCalc
Lesson 31-05's lab: the two-square inequality, chapter 30's opening statement, proved by hand from
one fact, that a square is never negative. The first proof writes the squares as products,
`2 * a * b ≤ a * a + b * b`, in a `calc` chain with an equation link and an inequality link. Which
tool does each link need, and why? The second proof states chapter 30's form,
`2 * a * b ≤ a ^ 2 + b ^ 2`, in one line. Neither says anything about natural numbers or `Float`.
-/
namespace AmGmCalc

/-- The two-square inequality: twice the product of two reals is at most the sum of their squares. -/
theorem two_mul_le_sq_add_sq (a b : ℝ) : 2 * a * b ≤ a * a + b * b := by
  have hsq := sq_nonneg (a - b) -- @at s1
  calc 2 * a * b -- @at s2
      = a * a + b * b - (a - b) * (a - b) := by
        ring -- @at s3
    _ ≤ a * a + b * b := by
        linarith -- @at s4

/-- The same inequality, with the square handed to `linarith` in its brackets. -/
theorem two_mul_le_sq_add_sq' (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  linarith [sq_nonneg (a - b)] -- @at o1

end AmGmCalc
