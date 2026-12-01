-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RoundUpSeven.Hidden
open RoundUpSeven

/-- The numbers every statement is decided on: zero, one, around one week, around two weeks, and
around seven weeks. -/
def inputs : List Nat := [0, 1, 6, 7, 8, 13, 14, 15, 48, 49, 50]

-- @lesson 12-01
#guard roundUpTo7 15 == 21

-- @lesson 12-03
#guard roundUpTo7 0 == 0

/-- Witness: the hypotheses of `multiple_add` hold together, at 7 and 14. -/
-- @lesson 12-02
theorem multiple_add_witness : (7 + 14) % 7 = 0 :=
  FixMultiples.multiple_add 7 14 (by decide) (by decide)

end RoundUpSeven.Hidden
