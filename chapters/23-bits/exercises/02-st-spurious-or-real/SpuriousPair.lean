-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SpuriousPair
Read-the-state item for lesson 23-02. In `demos/ThreeAttempts.lean`, `bv_decide` reported an
assignment for `midSafe` that it called potentially spurious. Here you check that pair against the
real definition: is the midpoint of that pair between `lo` and `hi`?
-/
namespace SpuriousPair

/-- A midpoint that does not add `lo` and `hi`. -/
def midSafe (lo hi : UInt64) : UInt64 := lo + (hi - lo) / 2

/-- At the pair `bv_decide` reported (`lo = 2 ^ 63`, `hi = 2 ^ 64 - 1`), the real `midSafe` lies
between `lo` and `hi`. -/
-- >>> GAP g1 (read-state): let Lean compute the real midpoint of this one pair.
theorem midSafe_in_range_at_reported_pair :
    (0x8000_0000_0000_0000 : UInt64) ≤ midSafe 0x8000_0000_0000_0000 0xFFFF_FFFF_FFFF_FFFF ∧
      midSafe 0x8000_0000_0000_0000 0xFFFF_FFFF_FFFF_FFFF ≤ 0xFFFF_FFFF_FFFF_FFFF := by
  sorry -- GAP
-- <<< GAP g1

end SpuriousPair
