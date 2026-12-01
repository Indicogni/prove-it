-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Types
Lesson 01-02: the same arithmetic on two types. Put the cursor at the end of a line and read
what Lean prints in the Infoview. Predict first. Then change a type ascription such as
`(5 : Int)` to `(5 : Nat)`, or remove it, and predict again.
-/
namespace Types

-- What type does each expression have? `#check` prints the expression, a colon, and its type.
#check 5 - 7
#check (5 : Int) - 7
#check 7 / 2
#check (-7 : Int) / 2
#check true
#check "quota"

-- The same subtraction on two types.
#eval 5 - 7 -- @at natSub
#eval (5 : Int) - 7 -- @at intSub

-- Division and remainder: on `Nat`, on `Int` with a negative number, and by zero.
#eval 7 / 2 -- @at natDiv
#eval 7 % 2 -- @at natMod
#eval (-7 : Int) / 2 -- @at intDiv
#eval (-7 : Int) % 2 -- @at intMod
#eval 7 / 0 -- @at divZero
#eval 7 % 0 -- @at modZero

-- One type for the whole line: each operation, from the left, happens on that type.
#eval (4 : Nat) - 6 + 10 -- @at chainNat
#eval (4 : Int) - 6 + 10 -- @at chainInt

-- Quotient times divisor, plus remainder: do you get back the number you started from?
#eval 7 / 2 * 2 + 7 % 2 -- @at rebuild
#eval (-7 : Int) / 2 * 2 + (-7 : Int) % 2 -- @at rebuildInt

-- School algebra says a - b + b is a. Is it, here?
#eval (2 : Nat) - 6 + 6 -- @at lawNat
#eval (2 : Int) - 6 + 6 -- @at lawInt

-- A customer has 0 tokens left and asks for 500. The gateway computes `remaining - cost` and
-- serves the request when that is at least 0. On `Nat`:
#eval (0 : Nat) - 500 -- @at quotaNat
#eval (0 : Nat) - 500 ≥ 0 -- @at quotaNatServe
-- On `Int`:
#eval (0 : Int) - 500 -- @at quotaInt
#eval (0 : Int) - 500 ≥ 0 -- @at quotaIntServe

end Types
