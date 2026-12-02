-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FloorAverage
Core exercise (math lens) for lesson 23-04. On paper, the floor of the average of `a ≤ b` is
`a` plus the floor of half the gap: ⌊(a + b) / 2⌋ = a + ⌊(b − a) / 2⌋. The safe midpoint computes
the right-hand side with 64-bit words, where nothing wraps when `lo ≤ hi`. You prove that, read
as a natural number, it is the left-hand side. Nothing here covers `lo > hi`.
-/
namespace FloorAverage

/-- A midpoint that does not wrap when `lo ≤ hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/-- When `lo ≤ hi`, the safe midpoint, read as a natural number, is the floor of the average. -/
theorem midSafe_toNat (lo hi : UInt64) (h : lo ≤ hi) :
    (midSafe lo hi).toNat = (lo.toNat + hi.toNat) / 2 := by
  -- >>> GAP g1 (core): the safe midpoint, as a number, is the floor of the average.
  have hsub := UInt64.toNat_sub_of_le hi lo h
  have hhi := UInt64.toNat_lt hi
  rw [UInt64.le_iff_toNat_le] at h
  unfold midSafe
  rw [UInt64.toNat_add, UInt64.toNat_div, hsub]
  have h2 : (2 : UInt64).toNat = 2 := rfl
  rw [h2]
  omega
  -- <<< GAP g1

/-- Witness: two offsets near the top of the range, where the true sum does not fit in 64 bits. -/
theorem midSafe_toNat_witness :
    (midSafe 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE).toNat =
      ((0xFFFF_FFFF_FFFF_FFF0 : UInt64).toNat + (0xFFFF_FFFF_FFFF_FFFE : UInt64).toNat) / 2 :=
  midSafe_toNat 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE (by decide)

end FloorAverage
