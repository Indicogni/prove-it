-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Rep 09 pins the learner's `squares` by its values; any honest
-- well-founded definition computes them, and `#guard` runs the compiled code, so no unfolding is
-- needed here. Lean finds no measure for this recursion on its own (the call is on `w % h`), so a
-- definition without `termination_by` does not elaborate.
namespace SquareCuts.Hidden
open SquareCuts

-- @lesson 09-03
#guard squares 7 0 == 0

-- @lesson 09-03
#guard squares 0 4 == 0

-- @lesson 09-03
#guard squares 13 5 == 6

-- @lesson 09-03
#guard squares 6 4 == 3

-- @lesson 09-03
#guard squares 5 13 == 6

-- @lesson 09-03
#guard squares 34 21 == 8

-- @lesson 09-03
#guard squares 1000 1 == 1000

end SquareCuts.Hidden
