-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhatUInt64Is
Lesson 23-01: what `UInt64` and `BitVec` are, as Lean prints their definitions. What is inside a
`UInt64`, and what is inside that? Compare the last field with `Fin n` from lesson 21-03.
-/
namespace WhatUInt64Is

/--
info: structure UInt64 : Type
number of parameters: 0
fields:
  UInt64.toBitVec : BitVec 64
constructor:
  UInt64.ofBitVec (toBitVec : BitVec 64) : UInt64
-/
#guard_msgs in
#print UInt64

/--
info: structure BitVec (w : Nat) : Type
number of parameters: 1
fields:
  BitVec.toFin : Fin (2 ^ w)
constructor:
  BitVec.ofFin {w : Nat} (toFin : Fin (2 ^ w)) : BitVec w
-/
#guard_msgs in
#print BitVec

/-- info: 0x05#8 -/
#guard_msgs in
#eval 5#8

/-- info: 0x00#8 -/
#guard_msgs in
#eval 255#8 + 1#8

/-- info: 255 -/
#guard_msgs in
#eval (255#8).toNat

end WhatUInt64Is
