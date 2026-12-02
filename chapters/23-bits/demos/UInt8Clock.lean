-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UInt8Clock
Lesson 23-01: arithmetic on `UInt8`, an unsigned 8-bit number. What is one more than 255? What
does a numeral that is too large become? Compare each value with the `Nat` answer.
-/
namespace UInt8Clock

/-- info: 256 -/
#guard_msgs in
#eval UInt8.size

/-- info: 0 -/
#guard_msgs in
#eval (255 : UInt8) + 1

/-- info: 44 -/
#guard_msgs in
#eval (200 : UInt8) + 100

/-- info: 44 -/
#guard_msgs in
#eval (300 : UInt8)

/-- info: 256 -/
#guard_msgs in
#eval (255 : UInt8).toNat + 1

/-- info: 0 -/
#guard_msgs in
#eval ((255 : UInt8) + 1).toNat

/-- info: 0 -/
#guard_msgs in
#eval (2 ^ 64 : UInt64)

end UInt8Clock
