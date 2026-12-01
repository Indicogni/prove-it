-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace BuildFunctions.Hidden
open BuildFunctions

-- Four times 5 is 20.
-- @lesson 01-03
#guard quadruple 5 == 20

-- Four times 0 is 0.
-- @lesson 01-03
#guard quadruple 0 == 0

-- Four times 7 is 28: an odd input, so halving cannot hide a mistake.
-- @lesson 01-03
#guard quadruple 7 == 28

-- 3 to the fourth power is 81.
-- @lesson 01-03
#guard fourthPower 3 == 81

-- 2 to the fourth power is 16.
-- @lesson 01-03
#guard fourthPower 2 == 16

-- The average of 10 and 4 is 7.
-- @lesson 01-03
#guard halfwayFrom10 4 == 7

-- The average of 10 and 20 is 15.
-- @lesson 01-03
#guard halfwayFrom10 20 == 15

-- The average of 10 and 5 is 7, rounded down.
-- @lesson 01-03
#guard halfwayFrom10 5 == 7

end BuildFunctions.Hidden
