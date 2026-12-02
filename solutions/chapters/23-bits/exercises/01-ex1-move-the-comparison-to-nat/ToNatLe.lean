-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ToNatLe
Warm-up for lesson 23-01. A log reader holds two byte offsets as `UInt64` words and knows that
one is at most the other. The arithmetic it wants to do next is about natural numbers, so the
comparison has to cross to `Nat` first. `omega` alone cannot make the crossing
(`demos/OmegaBlindToUInt.lean`); you make it with one library fact.
-/
namespace ToNatLe

/-- If `a ≤ b` as `UInt64` words, then `a.toNat ≤ b.toNat` as natural numbers. -/
-- >>> GAP g1 (warm-up): the comparison of words in `h`, as a comparison of numbers.
theorem toNat_le_of_le (a b : UInt64) (h : a ≤ b) : a.toNat ≤ b.toNat := by
  rw [UInt64.le_iff_toNat_le] at h
  exact h
-- <<< GAP g1

/-- Witness: the theorem applied to the offsets 5 and 7, so its hypothesis can be met. -/
theorem toNat_le_of_le_witness : (5 : UInt64).toNat ≤ (7 : UInt64).toNat :=
  toNat_le_of_le 5 7 (by decide)

end ToNatLe
