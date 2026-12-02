-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoolBitCards
Lesson 23-03: the two pieces of notation a one-bit circuit needs. `^^` is xor on `Bool`: true when
exactly one side is true. `Bool.toNat` reads a bit as a number. Predict each line first.
-/
namespace BoolBitCards

/-- info: Bool.toNat (b : Bool) : Nat -/
#guard_msgs in
#check Bool.toNat

/-- info: (false, true, true, false) -/
#guard_msgs in
#eval (false ^^ false, false ^^ true, true ^^ false, true ^^ true)

/-- info: (0, 1) -/
#guard_msgs in
#eval (false.toNat, true.toNat)

end BoolBitCards
