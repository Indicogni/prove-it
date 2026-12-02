-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace FullAdder.Hidden

-- No input is 1: the column adds to 0, so nothing carries.
-- @lesson 23-03
#guard carryBit false false false == false

-- Only the carry in is 1: the column adds to 1, which fits in the sum bit.
-- @lesson 23-03
#guard carryBit false false true == false

-- One operand and the carry in are 1: the column adds to 2, binary 10, so 1 carries.
-- @lesson 23-03
#guard carryBit true false true == true

-- The other operand and the carry in: 2 again, so 1 carries.
-- @lesson 23-03
#guard carryBit false true true == true

-- Both operands, no carry in: 2, so 1 carries.
-- @lesson 23-03
#guard carryBit true true false == true

-- All three are 1: the column adds to 3, binary 11, sum bit 1 and carry 1.
-- @lesson 23-03
#guard carryBit true true true == true

end FullAdder.Hidden
