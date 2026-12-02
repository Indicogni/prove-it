-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MidpointSpec.Hidden

/-- The pairs every statement is decided on: ordinary offsets, pairs whose sum is exactly
`2 ^ 64` or one below it, pairs at the top of the range, and one pair out of order. -/
def inputs : List (UInt64 × UInt64) :=
  [(0, 0), (1, 1), (0, 10), (3, 7), (100, 4096),
   (0x7FFF_FFFF_FFFF_FFFF, 0x8000_0000_0000_0000), (0x7FFF_FFFF_FFFF_FFFF, 0x8000_0000_0000_0001),
   (0x8000_0000_0000_0000, 0x8000_0000_0000_0000),
   (0xFFFF_FFFF_FFFF_FFF0, 0xFFFF_FFFF_FFFF_FFFE),
   (0xFFFF_FFFF_FFFF_FFFF, 0xFFFF_FFFF_FFFF_FFFF), (10, 3)]

end MidpointSpec.Hidden
