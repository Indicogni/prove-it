-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForgotSubLemma
Lesson 23-04: the proof of the repaired payments check, with one line left out. Every comparison
has been moved to `Nat`, and the goal is linear arithmetic. Why does `omega` still refuse the
first case? Read the facts its report lists.
-/
namespace ForgotSubLemma

/-- The repaired check: the price against the balance, then the fee against what is left. -/
def safeCanAfford (bal cost fee : UInt64) : Bool := cost ≤ bal && fee ≤ bal - cost

theorem safeCanAfford_iff (bal cost fee : UInt64) :
    safeCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
  unfold safeCanAfford
  by_cases h : cost ≤ bal
  · rw [UInt64.le_iff_toNat_le] at h
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le]
    omega
  · rw [UInt64.le_iff_toNat_le] at h
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le]
    omega

end ForgotSubLemma
