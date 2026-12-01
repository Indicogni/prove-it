-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace TriangleForm.Hidden
open TriangleForm

-- 0 + 1 + 2 + 3 + 4 is 10.
-- @lesson 01-03
#guard triangle 4 == 10

-- An even input: division that rounds down too early loses a half here.
-- @lesson 01-03
#guard triangle 2 == sumTo 2

-- The closed form agrees with the sum at every input from 0 to 100.
-- @lesson 01-03
#guard (List.range 101).all (fun n => triangle n == sumTo n)

end TriangleForm.Hidden
