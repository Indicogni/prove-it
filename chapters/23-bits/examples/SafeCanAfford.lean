-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SafeCanAfford
Lesson 23-04. The payments check, repaired so that it never adds the price and the fee. Does it
say yes exactly when the balance covers the price plus the fee, read as natural numbers? Step
through the proof: where is the guard `cost ≤ bal` used, and after which step does no hypothesis
compare two `UInt64` words? Nothing here models how the balance changes after the check.
-/
namespace SafeCanAfford

/-- The affordability check as shipped: it adds the price and the fee first, so the sum can wrap. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

/-- The repair: compare the price with the balance, then the fee with what is left. When
`cost ≤ bal` fails, the `&&` is `false` whatever `bal - cost` is, so a wrapped difference never
decides the answer. -/
def safeCanAfford (bal cost fee : UInt64) : Bool := cost ≤ bal && fee ≤ bal - cost

theorem safeCanAfford_iff (bal cost fee : UInt64) :
    safeCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
  unfold safeCanAfford -- @at s1
  by_cases h : cost ≤ bal -- @at s2
  · have hsub := UInt64.toNat_sub_of_le bal cost h -- @at s3
    rw [UInt64.le_iff_toNat_le] at h -- @at s4
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le, hsub] -- @at s5
    omega -- @at s6
  · rw [UInt64.le_iff_toNat_le] at h -- @at s7
    simp only [Bool.and_eq_true, decide_eq_true_eq, UInt64.le_iff_toNat_le] -- @at s8
    omega -- @at s9

-- The chapter's opening example: a balance of 100, the largest price, a fee of 2.
#eval canAfford 100 0xFFFF_FFFF_FFFF_FFFF 2 -- @at hookOld
#eval safeCanAfford 100 0xFFFF_FFFF_FFFF_FFFF 2 -- @at hookNew

-- An ordinary purchase: a balance of 100, a price of 70, a fee of 5.
#eval safeCanAfford 100 70 5 -- @at ordinary

end SafeCanAfford
