-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Maintainer notes (not learner text; the shipped `check.toml` holds no answers). CP3-S spec item,
  twin, redesigned in round 1 so that it is an isomorph of the gateway item: Part A is a lookup over
  a list with list-bounded quantifiers, Part B a round-up division whose sum wraps (and here a
  difference too). Part A: `spec` is a mutation item on the supplied `freePort`, decided on `inputs`
  below against the hand mutants M1–M9 and the killable systematic mutants. The reference statement
  is sound (`none`, or a candidate that is not in use) and complete (a free candidate means an
  answer), each bounded by the candidate list. Which free candidate is returned is outside it.
  Part B: `ticks` is a learner definition graded by the locked `ticks_toNat` and the `#guard`s below;
  the reference is `if now < deadline then (deadline - now - 1) / 10 + 1 else 0`, which never
  computes a wrapping value. The grader checks the value only, as in the primary. `grind` is denied
  as in the primary. Interleaves 22-04, 12-01, 12-04, 10-02, 08-01, 09-02 (`List.mem_cons`), 12-03
  (truncating subtraction on `Nat`), 23-01 (wrap or truncate), 23-02 and 23-04.
-/
namespace Connections.Hidden
open Connections

/-- The (used ports, candidates) pairs every statement is decided on: no candidates; one free and
one taken candidate; the free candidate second and third; every candidate taken; only port 0 free;
a free candidate followed by a taken one (an off-by-one picker is wrong); a port taken earlier than
the most recent one; a longer list with the free port last. -/
def inputs : List (List Nat × List Nat) :=
  [([], []), ([], [5]), ([5], [5]), ([5], [5, 6]), ([5, 6], [5, 6, 7]), ([5, 6, 7], [5, 6, 7]),
   ([5, 6], [5, 6, 0]), ([0], [0, 3]), ([6], [5, 6]), ([3, 9], [9, 4, 3]),
   ([1, 2, 3, 4], [1, 2, 3, 4, 8]), ([8], [2, 8]), ([], [0])]

-- @lesson 23-04
#guard ticks 27 7 == 2

-- @lesson 23-04
#guard ticks 28 7 == 3

-- @lesson 23-01
#guard ticks 3 10 == 0

-- @lesson 23-01
#guard ticks 5 5 == 0

-- @lesson 23-01
#guard ticks 0 10 == 0

-- @lesson 23-02
#guard ticks 0xFFFF_FFFF_FFFF_FFFF 0 == 1844674407370955162

-- @lesson 23-02
#guard ticks 0xFFFF_FFFF_FFFF_FFFF 0xFFFF_FFFF_FFFF_FFF5 == 1

-- @lesson 23-02
#guard ticks 0 0xFFFF_FFFF_FFFF_FFFF == 0

end Connections.Hidden
