-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace RatioChain.Hidden

-- 100 / 5 is 20 and 10 / 2 is 5, so the chain gives some 4.
-- @lesson 02-06
#guard ratioOfRatios 100 5 10 2 == some 4

-- The first divisor is zero, so the chain has no result.
-- @lesson 02-06
#guard ratioOfRatios 100 0 10 2 == none

-- The second divisor is zero, so the chain has no result.
-- @lesson 02-06
#guard ratioOfRatios 100 5 10 0 == none

-- 1 / 2 rounds down to 0, so the last division has a zero divisor and the chain has no result.
-- @lesson 02-06
#guard ratioOfRatios 100 5 1 2 == none

-- Rounding down happens at each step: 7 / 2 is 3, 9 / 4 is 2, and 3 / 2 is 1.
-- @lesson 02-06
#guard ratioOfRatios 7 2 9 4 == some 1

end RatioChain.Hidden
