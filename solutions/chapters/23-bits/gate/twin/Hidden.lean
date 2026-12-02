-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SatCounter.Hidden
open SatCounter

-- Small sums are ordinary sums.
-- @lesson 23-01
#guard satAdd 1 2 == 3
-- @lesson 23-01
#guard satAdd 0 0 == 0

-- Adding nothing changes nothing, even at the top of the range.
-- @lesson 23-04
#guard satAdd 5 0 == 5
-- @lesson 23-04
#guard satAdd 0xFFFF_FFFF_FFFF_FFFF 0 == 0xFFFF_FFFF_FFFF_FFFF

-- An exact fit: the true sum is the largest UInt64, with no wrap.
-- @lesson 23-04
#guard satAdd 0x8000_0000_0000_0000 0x7FFF_FFFF_FFFF_FFFF == 0xFFFF_FFFF_FFFF_FFFF
-- @lesson 23-04
#guard satAdd 0 0xFFFF_FFFF_FFFF_FFFF == 0xFFFF_FFFF_FFFF_FFFF

-- One past the top: the shipped bump wraps to 0 here.
-- @lesson 23-02
#guard satAdd 0xFFFF_FFFF_FFFF_FFFF 1 == 0xFFFF_FFFF_FFFF_FFFF
-- @lesson 23-02
#guard satAdd 1 0xFFFF_FFFF_FFFF_FFFF == 0xFFFF_FFFF_FFFF_FFFF

-- Two halves of the range, and every bit set on both sides.
-- @lesson 23-02
#guard satAdd 0x8000_0000_0000_0000 0x8000_0000_0000_0000 == 0xFFFF_FFFF_FFFF_FFFF
-- @lesson 23-01
#guard satAdd 0xFFFF_FFFF_FFFF_FFFF 0xFFFF_FFFF_FFFF_FFFF == 0xFFFF_FFFF_FFFF_FFFF

/-- Witness: `satAdd_toNat` at the top of the range, where the shipped `bump` wraps to 0. The
capped sum there is the largest `UInt64`, not a small number. -/
-- @lesson 23-04
theorem saturates_witness : (satAdd 0xFFFF_FFFF_FFFF_FFFF 1).toNat = 2 ^ 64 - 1 :=
  (satAdd_toNat 0xFFFF_FFFF_FFFF_FFFF 1).trans (by decide)

end SatCounter.Hidden
