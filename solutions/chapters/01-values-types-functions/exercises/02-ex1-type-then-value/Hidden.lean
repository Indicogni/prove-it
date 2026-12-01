-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TypeThenValue.Hidden
open TypeThenValue

-- v1 is the value of 9 - 12 + 20 on the natural numbers, where 9 - 12 stops at zero.
-- @lesson 01-02
#guard v1 == (9 : Nat) - 12 + 20

-- v2 is the value of 9 - 12 + 20 on the integers.
-- @lesson 01-02
#guard v2 == (9 : Int) - 12 + 20

-- v3 is the value of the Nat division 17 / 5, which rounds down.
-- @lesson 01-02
#guard v3 == 17 / 5

-- v4 is the remainder 17 % 5.
-- @lesson 01-02
#guard v4 == 17 % 5

-- v5 is the value of 100 / 7 * 7 + 100 % 7: quotient times divisor plus remainder.
-- @lesson 01-02
#guard v5 == 100 / 7 * 7 + 100 % 7

end TypeThenValue.Hidden
