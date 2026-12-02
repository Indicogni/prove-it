-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ByteArithmetic
Lesson 23-00: numbers written in binary and in hexadecimal, a byte's worth of arithmetic done by
hand with `%`, and the two bytes of a port number. Natural numbers only. Predict each value
before you read it.
-/
namespace ByteArithmetic

/-- info: 10 -/
#guard_msgs in
#eval 0b1010

/-- info: 255 -/
#guard_msgs in
#eval 0xFF

/-- info: ['1', '0', '1', '0'] -/
#guard_msgs in
#eval Nat.toDigits 2 10

/-- info: 44 -/
#guard_msgs in
#eval (200 + 100) % 256

/-- info: 254 -/
#guard_msgs in
#eval (3 + 256 - 5) % 256

/-- info: 443 -/
#guard_msgs in
#eval 0x01BB

/-- info: [1, 187] -/
#guard_msgs in
#eval [443 / 256, 443 % 256]

/-- info: [187, 1] -/
#guard_msgs in
#eval [443 % 256, 443 / 256]

end ByteArithmetic
