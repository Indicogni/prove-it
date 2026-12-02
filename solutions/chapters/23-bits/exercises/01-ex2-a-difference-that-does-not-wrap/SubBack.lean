-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubBack
Core exercise (code lens) for lesson 23-01. A wallet holds a balance as a `UInt64` count of the
smallest currency unit. A withdrawal subtracts an amount; adding the amount back should give the
old balance. That holds when the withdrawal fits in the balance, and fails when it does not:
`UInt64` subtraction wraps instead of stopping at zero. You prove both halves. Nothing here
models two withdrawals at once or a balance stored anywhere but in this word.
-/
namespace SubBack

/-- When the withdrawal `b` fits in the balance `a`, the new balance plus the withdrawal, read as
natural numbers, is the old balance. -/
-- >>> GAP g1 (core): the withdrawal added back gives the old balance, as numbers.
theorem sub_add_toNat (a b : UInt64) (h : b ≤ a) : (a - b).toNat + b.toNat = a.toNat := by
  rw [UInt64.toNat_sub_of_le a b h]
  rw [UInt64.le_iff_toNat_le] at h
  omega
-- <<< GAP g1

/-- Without the condition, the claim fails for some balance and withdrawal. -/
-- >>> GAP g2 (core): a balance and a withdrawal that break the claim.
theorem sub_add_needs_le : ∃ a b : UInt64, (a - b).toNat + b.toNat ≠ a.toNat := by
  exact ⟨3, 5, by decide⟩
-- <<< GAP g2

/-- Witness: `sub_add_toNat` applied to a balance of 100 and a withdrawal of 30. -/
theorem sub_add_toNat_witness :
    ((100 : UInt64) - 30).toNat + (30 : UInt64).toNat = (100 : UInt64).toNat :=
  sub_add_toNat 100 30 (by decide)

end SubBack
