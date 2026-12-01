-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PageCount.Hidden
open PageCount

/-- The row counts every statement is decided on: none, one, a page minus one, exactly one page,
one page and one row, and the same around two pages and ten pages. -/
def inputs : List Nat := [0, 1, 9, 10, 11, 19, 20, 21, 99, 100, 101]

-- @lesson 12-01
#guard pagesNeeded 25 == 3

-- @lesson 12-03
#guard pagesNeeded 0 == 0

/-- Witness: the hypotheses of `overdraft_detected` hold together. From a balance of 20, take 15,
then ask for 10 from the 5 that is left. -/
-- @lesson 12-02
theorem overdraft_detected_witness : 20 < 15 + 10 :=
  FixLedger.overdraft_detected 20 15 10 5 (by decide) (by decide)

end PageCount.Hidden
