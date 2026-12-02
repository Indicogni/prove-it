-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopOfTheRange
Lesson 23-02: the binary-search midpoint at the top of the 64-bit range, one operation at a time.
Work out each line on paper first: what is `lo + hi` for this pair, and what is half of it?
-/
namespace TopOfTheRange

/-- The midpoint of `lo` and `hi`, as first written: add, then halve. -/
def midNaive (lo hi : UInt64) : UInt64 := (lo + hi) / 2

#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64) + 0xFFFF_FFFF_FFFF_FFFF -- @at e1
#eval midNaive 0xFFFF_FFFF_FFFF_FFFF 0xFFFF_FFFF_FFFF_FFFF -- @at e2
#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64).toNat + (0xFFFF_FFFF_FFFF_FFFF : UInt64).toNat -- @at e3

end TopOfTheRange
