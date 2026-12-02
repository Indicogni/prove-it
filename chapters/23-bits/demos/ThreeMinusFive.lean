-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeMinusFive
Lesson 23-01: the same subtraction, `3 - 5`, at four types. Which ones stop at zero, which go
below zero, and which wrap to the top of their range?
-/
namespace ThreeMinusFive

/-- info: 0 -/
#guard_msgs in
#eval (3 : Nat) - 5

/-- info: -2 -/
#guard_msgs in
#eval (3 : Int) - 5

/-- info: 254 -/
#guard_msgs in
#eval (3 : UInt8) - 5

/-- info: 18446744073709551614 -/
#guard_msgs in
#eval (3 : UInt64) - 5

end ThreeMinusFive
