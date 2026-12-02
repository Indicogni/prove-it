-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FixedWidthCards
Lesson 23-01: the `#check` cards of the constants that read a fixed-width word back as a natural
number, the sizes of the two word types, and two more bridge facts. Read each type: what goes in,
what comes out, and which statement carries a `% 2 ^ 8`?
-/
namespace FixedWidthCards

/-- info: UInt64.toNat (n : UInt64) : Nat -/
#guard_msgs in
#check UInt64.toNat

/-- info: UInt8.toNat (n : UInt8) : Nat -/
#guard_msgs in
#check UInt8.toNat

/-- info: BitVec.toNat {w : Nat} (x : BitVec w) : Nat -/
#guard_msgs in
#check BitVec.toNat

/-- info: UInt64.size : Nat -/
#guard_msgs in
#check UInt64.size

/-- info: 18446744073709551616 -/
#guard_msgs in
#eval UInt64.size

/-- info: UInt8.size : Nat -/
#guard_msgs in
#check UInt8.size

/-- info: UInt64.lt_iff_toNat_lt {a b : UInt64} : a < b ↔ a.toNat < b.toNat -/
#guard_msgs in
#check UInt64.lt_iff_toNat_lt

/-- info: UInt8.toNat_add (a b : UInt8) : (a + b).toNat = (a.toNat + b.toNat) % 2 ^ 8 -/
#guard_msgs in
#check UInt8.toNat_add

end FixedWidthCards
