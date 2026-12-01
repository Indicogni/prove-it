-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundClaims
Core exercise (code) for lesson 11-02. The corrected refund of lesson 11-01, and three claims a
teammate wrote about it. Each claim comes with its negation, and exactly one statement of each
pair is true. Look for a counterexample first; then prove the true statement of each pair.
-/
namespace RefundClaims

/-- The corrected refund of lesson 11-01, copied: add `amount` credits to a wallet holding
`balance` when the new balance stays within `cap`; otherwise fill the wallet to `cap`. -/
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap

/-- Claim 1: after a refund, the wallet holds at most `cap`. -/
theorem refundFixed_le_cap :
    ∀ balance amount cap : Nat, refundFixed balance amount cap ≤ cap := by
  -- >>> GAP g1 (core): prove the claim, or leave this slot as shipped and refute it below.
  intro balance amount cap
  by_cases hc : balance + amount ≤ cap
  · rw [refundFixed, ite_eq_left hc]
    exact hc
  · rw [refundFixed, ite_eq_right hc]
    omega
  -- <<< GAP g1

/-- Claim 1, negated. -/
theorem refundFixed_le_cap_neg :
    ¬ ∀ balance amount cap : Nat, refundFixed balance amount cap ≤ cap := by
  -- >>> GAP g2 (core): refute the claim, or leave this slot as shipped and prove it above.
  sorry -- GAP
  -- <<< GAP g2

/-- Claim 2: a refund never lowers the balance. -/
theorem le_refundFixed :
    ∀ balance amount cap : Nat, balance ≤ refundFixed balance amount cap := by
  -- >>> GAP g3 (core): prove the claim, or leave this slot as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g3

/-- Claim 2, negated. -/
theorem le_refundFixed_neg :
    ¬ ∀ balance amount cap : Nat, balance ≤ refundFixed balance amount cap := by
  -- >>> GAP g4 (core): refute the claim, or leave this slot as shipped and prove it above.
  intro h
  have hBad := h 150 10 100
  exact absurd hBad (by decide)
  -- <<< GAP g4

/-- Claim 3: a refund never lowers a balance that starts within the cap. -/
theorem le_refundFixed_of_le_cap :
    ∀ balance amount cap : Nat, balance ≤ cap → balance ≤ refundFixed balance amount cap := by
  -- >>> GAP g5 (core): prove the claim, or leave this slot as shipped and refute it below.
  intro balance amount cap h
  by_cases hc : balance + amount ≤ cap
  · rw [refundFixed, ite_eq_left hc]
    omega
  · rw [refundFixed, ite_eq_right hc]
    exact h
  -- <<< GAP g5

/-- Claim 3, negated. -/
theorem le_refundFixed_of_le_cap_neg :
    ¬ ∀ balance amount cap : Nat, balance ≤ cap → balance ≤ refundFixed balance amount cap := by
  -- >>> GAP g6 (core): refute the claim, or leave this slot as shipped and prove it above.
  sorry -- GAP
  -- <<< GAP g6

end RefundClaims
