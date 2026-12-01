-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace MulLoop.Hidden
open MulLoop

-- @lesson 08-04
#guard timesAcc 7 6 0 == 42

/-- `timesAcc_eq` at an accumulator that is not zero: the statement covers every `acc`. -/
-- @lesson 08-04
theorem acc_five : timesAcc 3 4 5 = times 3 4 + 5 :=
  timesAcc_eq 3 4 5

/-- `timesAcc_zero` at a concrete base and count. -/
-- @lesson 08-04
theorem zero_ten : timesAcc 2 10 0 = times 2 10 :=
  timesAcc_zero 2 10

/-- A tree with two nodes and three leaves. -/
def t0 : Tree :=
  Tree.node 5 (Tree.node 3 Tree.leaf Tree.leaf) Tree.leaf

/-- `leaves_graft` at the concrete tree `t0`. -/
-- @lesson 08-02
theorem graft_t0 : leaves (graft t0) = 2 * leaves t0 :=
  leaves_graft t0

-- @lesson 08-02
#guard leaves (graft t0) == 6 && leaves t0 == 3

end MulLoop.Hidden
