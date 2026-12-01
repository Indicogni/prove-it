-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FloorDivision
Lesson 01-02: division and remainder on `Nat` and on `Int`. What is 7 divided by 2 when the
answer must be a whole number? What happens with a negative number, as the dividend or as the divisor, and with division by zero?
-/
namespace FloorDivision

/-- info: 3 -/
#guard_msgs in
#eval 7 / 2

/-- info: 1 -/
#guard_msgs in
#eval 7 % 2

/-- info: 3 -/
#guard_msgs in
#eval (7 : Int) / 2

/-- info: -4 -/
#guard_msgs in
#eval (-7 : Int) / 2

/-- info: 1 -/
#guard_msgs in
#eval (-7 : Int) % 2

/-- info: -3 -/
#guard_msgs in
#eval (7 : Int) / (-2)

/-- info: 1 -/
#guard_msgs in
#eval (7 : Int) % (-2)

/-- info: 0 -/
#guard_msgs in
#eval 7 / 0

/-- info: 7 -/
#guard_msgs in
#eval 7 % 0

#eval 7 / 2 -- @at natDiv
#eval 7 % 2 -- @at natMod
#eval (-7 : Int) / 2 -- @at intDivNeg
#eval (7 : Int) / (-2) -- @at intDivNegDivisor
#eval (7 : Int) % (-2) -- @at intModNegDivisor
#eval 7 / 0 -- @at divZero

end FloorDivision
