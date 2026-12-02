-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CastInequality
Core exercise for lesson 30-05. Two statements about natural numbers read as other numbers. In
the first, the two-squares inequality has its right side cast as one natural number; the lemma
`two_mul_le_add_sq` speaks about real numbers. In the second, a difference of natural numbers is
cast to an integer. In each, the cast sits in a place the lemma does not expect until you move it.
-/
namespace CastInequality

/-- The two-squares inequality for natural numbers `m` and `n`, with the sum of squares computed
in `ℕ` and then read as a real number. -/
theorem two_mul_le_cast_sum (m n : ℕ) : 2 * (m : ℝ) * n ≤ ((m ^ 2 + n ^ 2 : ℕ) : ℝ) := by
  -- >>> GAP g1 (core): move the cast inward, then apply the two-squares lemma.
  simp only [Nat.cast_add, Nat.cast_pow]
  exact two_mul_le_add_sq (m : ℝ) n
  -- <<< GAP g1

/-- When `b ≤ a`, the natural-number difference `a - b`, read as an integer, is the integer
difference of `a` and `b`. -/
theorem cast_of_difference (a b : ℕ) (h : b ≤ a) : ((a - b : ℕ) : ℤ) = (a : ℤ) - b := by
  -- >>> GAP g2 (core): show the cast of the difference is the difference of the casts.
  exact Nat.cast_sub h
  -- <<< GAP g2

/-- `cast_of_difference` applied to `0 ≤ 1`. -/
theorem cast_of_difference_witness : ((1 - 0 : ℕ) : ℤ) = ((1 : ℕ) : ℤ) - ((0 : ℕ) : ℤ) :=
  cast_of_difference 1 0 (Nat.zero_le 1)

end CastInequality
