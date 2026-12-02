-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MidNaiveTests
Lesson 23-02: the midpoint a binary search over a 64-bit range uses, written the way most people
first write it. Three tests with ordinary offsets pass. Then one pair near the top of the range.
Is the midpoint between `lo` and `hi`?
-/
namespace MidNaiveTests

/-- The midpoint of `lo` and `hi`, as first written: add, then halve. -/
def midNaive (lo hi : UInt64) : UInt64 := (lo + hi) / 2

#guard midNaive 10 20 == 15
#guard midNaive 0 1000000 == 500000
#guard midNaive 4096 8192 == 6144

/-- info: 9223372036854775799 -/
#guard_msgs in
#eval midNaive 0xFFFF_FFFF_FFFF_FFF0 0xFFFF_FFFF_FFFF_FFFE

end MidNaiveTests
