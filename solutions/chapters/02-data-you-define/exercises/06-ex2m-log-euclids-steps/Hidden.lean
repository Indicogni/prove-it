-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace GcdLog.Hidden

-- From (252, 105) with an empty log: the gcd is 21, and the log holds the four pairs in the
-- order they were visited.
-- @lesson 02-06
#guard Id.run ((gcdSteps 20 252 105).run []) == (21, [(252, 105), (105, 42), (42, 21), (21, 0)])

-- From (48, 18): the gcd is 6, after four pairs.
-- @lesson 02-06
#guard Id.run ((gcdSteps 20 48 18).run []) == (6, [(48, 18), (18, 12), (12, 6), (6, 0)])

-- A log that already holds a pair keeps it at the front: each step adds at the end.
-- @lesson 02-06
#guard Id.run ((gcdSteps 20 9 6).run [(0, 0)]) == (3, [(0, 0), (9, 6), (6, 3), (3, 0)])

-- With fuel 2 the work stops after two pairs and returns the first number of the last call.
-- @lesson 02-06
#guard Id.run ((gcdSteps 2 252 105).run []) == (42, [(252, 105), (105, 42)])

end GcdLog.Hidden
