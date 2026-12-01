-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace NatAlgebra.Hidden
open NatAlgebra

-- v1 is the value of 3 - 8 + 10 on the natural numbers: the subtraction stops at zero first.
-- @lesson 01-02
#guard v1 == (3 : Nat) - 8 + 10

-- v2 is the value of 3 + 10 - 8 on the natural numbers: nothing stops at zero here.
-- @lesson 01-02
#guard v2 == (3 : Nat) + 10 - 8

-- At firstBreak, 5 - b + b is not 5.
-- @lesson 01-02
#guard (5 : Nat) - firstBreak + firstBreak != 5

-- At every smaller b, 5 - b + b is 5, so firstBreak is the first place the rule breaks.
-- @lesson 01-02
#guard (List.range firstBreak).all (fun b => (5 : Nat) - b + b == 5)

-- The customer still has some tokens.
-- @lesson 01-02
#guard quotaRemaining != 0

-- The request costs more than the customer has left.
-- @lesson 01-02
#guard quotaRemaining < quotaCost

-- And the Nat check still says yes: the subtraction stopped at zero before the comparison.
-- @lesson 01-02
#guard quotaRemaining - quotaCost ≥ 0

end NatAlgebra.Hidden
