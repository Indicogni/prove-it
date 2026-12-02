-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CastFixed
Lesson 30-05: the cast inequality, proved. The goal casts the whole product `2 * m * n` to a
real number; the two-squares lemma multiplies real numbers. One step changes the goal, one step
applies the lemma. Where are the cast arrows after the first step?
-/
namespace CastFixed

/-- The two-squares inequality for natural numbers `m` and `n`, read as real numbers. -/
theorem two_mul_le_cast_fixed (m n : ℕ) :
    ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  simp only [Nat.cast_mul, Nat.cast_ofNat] -- @at c1
  exact two_mul_le_add_sq (m : ℝ) n -- @at c2

end CastFixed
