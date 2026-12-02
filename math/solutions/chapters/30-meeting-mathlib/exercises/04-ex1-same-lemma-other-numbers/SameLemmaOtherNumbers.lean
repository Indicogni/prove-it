-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SameLemmaOtherNumbers
Warm-up for lesson 30-04. The two-squares inequality over three more number systems: the
rationals `ℚ`, the integers `ℤ` and the natural numbers `ℕ`. One Mathlib lemma covers all of
them, because Lean finds an answer to each of its square-bracket arguments for each type. Last,
the same inequality over `ℝ`, with every argument of the lemma written in its slot.
-/
namespace SameLemmaOtherNumbers

/-- The two-squares inequality for two rational numbers. -/
theorem on_rationals (p q : ℚ) : 2 * p * q ≤ p ^ 2 + q ^ 2 := by
  -- >>> GAP g1 (warm-up): close the goal with one `exact` line.
  exact two_mul_le_add_sq p q
  -- <<< GAP g1

/-- The two-squares inequality for two integers. -/
theorem on_integers (m n : ℤ) : 2 * m * n ≤ m ^ 2 + n ^ 2 := by
  -- >>> GAP g2 (warm-up): close the goal with one `exact` line.
  exact two_mul_le_add_sq m n
  -- <<< GAP g2

/-- The two-squares inequality for two natural numbers. -/
theorem on_naturals (x y : ℕ) : 2 * x * y ≤ x ^ 2 + y ^ 2 := by
  -- >>> GAP g3 (warm-up): close the goal with one `exact` line.
  exact two_mul_le_add_sq x y
  -- <<< GAP g3

/-- The two-squares inequality for two real numbers, with every argument of the lemma in its slot:
the type first, then one `_` per square-bracket argument, then the two numbers. -/
theorem on_reals_spelled_out (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  -- >>> GAP g4 (warm-up): one `exact` line that writes `@`, the type and every slot.
  exact @two_mul_le_add_sq ℝ _ _ _ _ _ _ a b
  -- <<< GAP g4

end SameLemmaOtherNumbers
