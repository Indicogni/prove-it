-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FastPredictions.Hidden
open FastPredictions

-- v1 is the value of the Nat subtraction 10 - 25.
-- @lesson 01-00
#guard v1 == (10 : Nat) - 25

-- v2 is the value of 10 - 25 + 30 on the integers.
-- @lesson 01-00
#guard v2 == (10 : Int) - 25 + 30

-- v3 is the value of 10 - 25 + 30 on the natural numbers.
-- @lesson 01-00
#guard v3 == (10 : Nat) - 25 + 30

-- v4 is the value of the Nat division 29 / 10.
-- @lesson 01-00
#guard v4 == 29 / 10

-- v5 is the value of average 9 4.
-- @lesson 01-00
#guard v5 == average 9 4

end FastPredictions.Hidden
