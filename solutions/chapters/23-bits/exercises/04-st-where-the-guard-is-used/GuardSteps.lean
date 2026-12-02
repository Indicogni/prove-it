-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GuardSteps
Read-the-state item for lesson 23-04. The repaired payments check and its proof, supplied, with
anchors `a1` to `a9`. Read the states, answer the questions in `ANSWERS.toml`, then use the
theorem: if a purchase passes the check, the same purchase with a smaller fee passes too.
Nothing here models a fee that changes after the check.
-/
namespace GuardSteps

/-- The repaired check: the price against the balance, then the fee against what is left. -/
def safeCanAfford (bal cost fee : UInt64) : Bool := cost ≤ bal && fee ≤ bal - cost

/-- The repaired check says yes exactly when the price plus the fee, as natural numbers, fits in
the balance. -/
theorem safeCanAfford_iff (bal cost fee : UInt64) :
    safeCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
  unfold safeCanAfford -- @at a1
  by_cases h : cost ≤ bal -- @at a2
  · have hsub := UInt64.toNat_sub_of_le bal cost h -- @at a3
    rw [UInt64.le_iff_toNat_le] at h -- @at a4
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le, hsub] -- @at a5
    omega -- @at a6
  · rw [UInt64.le_iff_toNat_le] at h -- @at a7
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le] -- @at a8
    omega -- @at a9

/-- A purchase that passes the check still passes with a smaller fee. -/
theorem safeCanAfford_smaller_fee (bal cost fee fee' : UInt64)
    (hok : safeCanAfford bal cost fee = true) (hle : fee' ≤ fee) :
    safeCanAfford bal cost fee' = true := by
  -- >>> GAP g1 (read-state): a smaller fee still passes the check.
  rw [safeCanAfford_iff] at hok ⊢
  rw [UInt64.le_iff_toNat_le] at hle
  omega
  -- <<< GAP g1

/-- Witness: a price of 70 with a fee of 5 passes on a balance of 100, so a fee of 2 passes. -/
theorem safeCanAfford_smaller_fee_witness : safeCanAfford 100 70 2 = true :=
  safeCanAfford_smaller_fee 100 70 5 2 (by decide) (by decide)

end GuardSteps
