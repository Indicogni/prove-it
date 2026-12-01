-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorClaims
Core exercise (math) for lesson 11-02. Three claims about divisibility on the natural numbers.
Each claim comes with its negation, and exactly one statement of each pair is true. Look for a
counterexample first; then prove the true statement of each pair.
-/
namespace DivisorClaims

/-- Claim 1: a divisor of `b` divides every multiple `b * c`. -/
theorem dvd_mul_of_dvd : ∀ a b c : Nat, a ∣ b → a ∣ b * c := by
  -- >>> GAP g1 (core): prove the claim, or leave this slot as shipped and refute it below.
  intro a b c h
  exact Nat.dvd_trans h ⟨c, by rfl⟩
  -- <<< GAP g1

/-- Claim 1, negated. -/
theorem dvd_mul_of_dvd_neg : ¬ ∀ a b c : Nat, a ∣ b → a ∣ b * c := by
  -- >>> GAP g2 (core): refute the claim, or leave this slot as shipped and prove it above.
  sorry -- GAP
  -- <<< GAP g2

/-- Claim 2: a divisor of a sum `b + c` divides `b`. -/
theorem dvd_of_dvd_add : ∀ a b c : Nat, a ∣ b + c → a ∣ b := by
  -- >>> GAP g3 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g3

/-- Claim 2, negated. -/
theorem dvd_of_dvd_add_neg : ¬ ∀ a b c : Nat, a ∣ b + c → a ∣ b := by
  -- >>> GAP g4 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  have hBad := h 2 1 1 (by decide)
  exact absurd hBad (by decide)
  -- <<< GAP g4

/-- Claim 3: 3 divides the product of any two consecutive numbers. -/
theorem three_dvd_mul_succ : ∀ n : Nat, 3 ∣ n * (n + 1) := by
  -- >>> GAP g5 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g5

/-- Claim 3, negated. -/
theorem three_dvd_mul_succ_neg : ¬ ∀ n : Nat, 3 ∣ n * (n + 1) := by
  -- >>> GAP g6 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  have hBad := h 1
  exact absurd hBad (by decide)
  -- <<< GAP g6

end DivisorClaims
