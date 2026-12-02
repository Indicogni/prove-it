-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidSafeRange
Warm-up for lesson 23-04. A binary search over the byte offsets of a large log file computes its
midpoint as `lo + (hi - lo) / 2`, which does not wrap when `lo ≤ hi`. You prove that the midpoint
lies between `lo` and `hi`, by the `.toNat` route: move every comparison to `Nat`, rewrite the
arithmetic, and let `omega` finish. Nothing here says the search calls it with `lo ≤ hi`.
-/
namespace MidSafeRange

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/-- When `lo ≤ hi`, the safe midpoint lies between `lo` and `hi`. -/
theorem midSafe_in_range (lo hi : UInt64) (h : lo ≤ hi) :
    lo ≤ midSafe lo hi ∧ midSafe lo hi ≤ hi := by
  have hsub := UInt64.toNat_sub_of_le hi lo h
  have hhi := UInt64.toNat_lt hi
  have h2 : (2 : UInt64).toNat = 2 := by
    -- >>> GAP g1 (warm-up): the word 2, read as a natural number, is the number 2.
    rfl
    -- <<< GAP g1
  rw [UInt64.le_iff_toNat_le] at h
  rw [UInt64.le_iff_toNat_le, UInt64.le_iff_toNat_le]
  unfold midSafe
  -- >>> GAP g2 (warm-up): rewrite the sum, the division and the difference into `Nat`, then finish.
  rw [UInt64.toNat_add, UInt64.toNat_div, hsub, h2]
  omega
  -- <<< GAP g2

/-- Witness: the pair of offsets near the top of the range that breaks `(lo + hi) / 2`. -/
theorem midSafe_in_range_witness :
    (0xFFFF_FFFF_FFFF_FFF0 : UInt64) ≤ midSafe 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE ∧
      midSafe 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE ≤ 0xFFFF_FFFF_FFFF_FFFE :=
  midSafe_in_range 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE (by decide)

end MidSafeRange
