-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CountMultiples.Hidden
open CountMultiples

-- The fast version, run as compiled code: below 10 the multiples of 3 are 0, 3, 6 and 9.
-- @lesson 41-05
#guard countBelowFast 10 == 4

-- At 0 there is nothing below.
-- @lesson 41-05
#guard countBelowFast 0 == 0

-- Below 1 only 0 counts.
-- @lesson 41-05
#guard countBelowFast 1 == 1

/-- Your `fast_eq` says that the fast version and the model agree at every `n`. -/
-- @lesson 41-05
theorem fast_eq_meaning (n : Nat) : countBelowFast n = countBelow n := by
  first
  | exact fast_eq n
  | exact (fast_eq n).symm

end CountMultiples.Hidden
