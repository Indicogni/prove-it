-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace QuotaFix.Hidden
open QuotaFix

-- A customer with 0 tokens asks for 500: the request is refused.
-- @lesson 01-03
#guard canCharge 0 500 == false

-- Exactly enough tokens: the request is allowed.
-- @lesson 01-03
#guard canCharge 500 500 == true

-- One token short: the request is refused.
-- @lesson 01-03
#guard canCharge 499 500 == false

-- Plenty of tokens: the request is allowed.
-- @lesson 01-03
#guard canCharge 1000 500 == true

-- An allowed request takes the cost off the balance.
-- @lesson 01-03
#guard charge 1000 500 == 500

-- A refused request leaves an empty balance at 0.
-- @lesson 01-03
#guard charge 0 500 == 0

-- A refused request leaves the balance as it was, not at 0.
-- @lesson 01-03
#guard charge 499 500 == 499

-- Exactly enough tokens: the balance becomes 0.
-- @lesson 01-03
#guard charge 500 500 == 0

-- Other costs: a small request that fits.
-- @lesson 01-03
#guard canCharge 3 2 == true

-- A small request that does not fit: the boundary is not tied to a cost of 500.
-- @lesson 01-03
#guard canCharge 2 3 == false

-- An allowed small request takes its own cost off the balance.
-- @lesson 01-03
#guard charge 10 4 == 6

-- A refused request keeps the balance, whatever the cost.
-- @lesson 01-03
#guard charge 4 10 == 4

end QuotaFix.Hidden
