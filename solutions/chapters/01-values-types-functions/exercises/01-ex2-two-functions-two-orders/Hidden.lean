-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TwoFunctions.Hidden
open TwoFunctions

-- Inside-out: once the inner call inc 4 is worked out, the expression is triple of that number.
-- @lesson 01-01
#guard insideFirst == inc 4

-- The frame triple k has the value of the whole expression.
-- @lesson 01-01
#guard triple insideFirst == triple (inc 4)

-- Outside-in: the body n + n + n names n three times, so unfolding triple copies its argument
-- once per occurrence; triple 1 counts the occurrences.
-- @lesson 01-01
#guard copiesOutsideFirst == triple 1

-- Both orders end at the value of triple (inc 4).
-- @lesson 01-01
#guard w1 == triple (inc 4)

-- triple 2 is the argument of inc, so inc adds one to it.
-- @lesson 01-01
#guard w2 == inc (triple 2)

-- Application binds tighter than +: triple 2 + 1 is (triple 2) + 1, not triple (2 + 1).
-- @lesson 01-01
#guard w3 == triple 2 + 1

end TwoFunctions.Hidden
