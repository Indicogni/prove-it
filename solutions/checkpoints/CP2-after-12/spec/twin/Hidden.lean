-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Multiples.Hidden
open Multiples

/-- The lists every statement is decided on: empty; 0 (a multiple of 3); one number on each side
of 3; a mixed list; repeats; a list with no multiple; multiples at both ends; numbers of 100 and
more (a filter that drops large multiples is wrong); a list of seven numbers. -/
def inputs : List (List Nat) :=
  [[], [0], [2], [3], [4], [1, 6], [3, 4, 9, 10], [6, 6], [1, 2, 4], [12, 5, 7, 15],
   [300, 1000, 999], [1, 102, 5, 99, 3000, 7, 18]]

-- @lesson 09-01
#guard multiples [] == []

-- @lesson 09-01
#guard multiples [3, 4, 9, 10] == [3, 9]

-- @lesson 12-03
#guard multiples [0, 1] == [0]

-- @lesson 09-02
#guard multiples [12, 5, 7, 15, 15] == [12, 15, 15]

-- @lesson 09-01
#guard multiples [300, 1000, 999] == [300, 999]

-- @lesson 09-02
#guard multiples [1, 102, 5, 99, 3000, 7, 18] == [102, 99, 3000, 18]

/-- Witness: the hypothesis of `multiples_none` holds for a real list, so the theorem is about
something. -/
-- @lesson 12-02
theorem multiples_none_witness : multiples [1, 5, 7] = [] :=
  multiples_none [1, 5, 7] (by decide)

end Multiples.Hidden
