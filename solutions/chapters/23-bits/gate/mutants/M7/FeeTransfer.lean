-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# FeeTransfer
Gate 23: an overflow-safe fee check for a wallet's transfers. Amounts are `UInt64` counts of the
smallest currency unit. The shipped check adds the amount, the fee and the minimum balance before
it compares, and the sum can wrap. You show that it approves a transfer the account cannot
cover, write a check that compares at 64 bits without wrapping, and prove it right for every
input. The file says nothing about concurrent transfers, signed amounts or currencies.
-/
namespace FeeTransfer

/-- The shipped check: the account at balance `bal` may send `amount`, pay `fee` and keep at least
`reserve`. It adds three 64-bit words, and the sum keeps only its low 64 bits. -/
def canTransfer (bal amount fee reserve : UInt64) : Bool :=
  amount + fee + reserve ≤ bal

-- >>> GAP s1 (gate): the repaired check, at 64 bits, with the same answer as the comparison in Nat for every input.
def safeTransfer (bal amount fee reserve : UInt64) : Bool :=
  amount ≤ bal && fee ≤ bal - amount && reserve ≤ bal - amount - fee
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
theorem sub_add_cancel_of_le (a b : UInt64) (h : b ≤ a) : a - b + b = a := by
  bv_decide

theorem toNat_sub_of_le' (a b : UInt64) (h : b ≤ a) : (a - b).toNat = a.toNat - b.toNat := by
  have e : (a - b + b).toNat = a.toNat := by rw [sub_add_cancel_of_le a b h]
  rw [UInt64.toNat_add] at e
  have ha := UInt64.toNat_lt a
  have hab := UInt64.toNat_lt (a - b)
  rw [UInt64.le_iff_toNat_le] at h
  omega
-- <<< GAP helpers

-- >>> GAP g1 (gate): inputs where the shipped check approves a transfer the account cannot cover.
theorem canTransfer_wraps : ∃ bal amount fee reserve : UInt64,
    canTransfer bal amount fee reserve = true ∧
      bal.toNat < amount.toNat + fee.toNat + reserve.toNat := by
  exact ⟨0, 0x8000_0000_0000_0000, 0x8000_0000_0000_0000, 0, by decide⟩
-- <<< GAP g1

-- >>> GAP g2 (gate): the repaired check approves exactly the transfers the balance covers.
theorem safeTransfer_iff (bal amount fee reserve : UInt64) :
    safeTransfer bal amount fee reserve = true ↔
      amount.toNat + fee.toNat + reserve.toNat ≤ bal.toNat := by
  unfold safeTransfer
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  by_cases h1 : amount ≤ bal
  · have e1 := toNat_sub_of_le' bal amount h1
    rw [UInt64.le_iff_toNat_le] at h1
    by_cases h2 : fee ≤ bal - amount
    · have e2 := toNat_sub_of_le' (bal - amount) fee h2
      rw [UInt64.le_iff_toNat_le, e1] at h2
      rw [UInt64.le_iff_toNat_le, UInt64.le_iff_toNat_le, UInt64.le_iff_toNat_le, e2, e1]
      omega
    · rw [UInt64.le_iff_toNat_le, e1] at h2
      rw [UInt64.le_iff_toNat_le, UInt64.le_iff_toNat_le, e1]
      omega
  · rw [UInt64.le_iff_toNat_le] at h1
    rw [UInt64.le_iff_toNat_le]
    omega
-- <<< GAP g2

end FeeTransfer
