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
# TargetedAlgebra
Lesson 31-05: two tactics that act on one chosen part of a problem. `linear_combination` proves
an equation from equations, with coefficients you choose; `ring_nf at h` rewrites a hypothesis
into its normal form. What does each one leave for the next line? Everything here is over ℝ.
-/
namespace TargetedAlgebra

/-- From the sum and the difference of two numbers, one of the numbers. -/
theorem x_eq_three (x y : ℝ) (h1 : x + y = 5) (h2 : x - y = 1) : x = 3 := by
  linear_combination (h1 + h2) / 2 -- @at l1

/-- A second system with the same answer for `x`: which multiple of `h1 + h2` is `x = 3`? -/
theorem x_eq_three_again (x y : ℝ) (h1 : 2 * x + y = 7) (h2 : x - y = 2) : x = 3 := by
  linear_combination (h1 + h2) / 3 -- @at l3

/-- Equal numbers have equal squares; the coefficient here is an expression, not a number. -/
theorem sq_eq_sq_of_eq (a b : ℝ) (h : a = b) : a ^ 2 = b ^ 2 := by
  linear_combination (a + b) * h -- @at l2

/-- If the "freshman's square" held for `a` and `b`, what would that say about `a * b`? -/
theorem freshman_square (a b : ℝ) (h : (a + b) ^ 2 = a ^ 2 + b ^ 2) : a * b = 0 := by
  ring_nf at h -- @at r1
  linarith -- @at r2

end TargetedAlgebra
