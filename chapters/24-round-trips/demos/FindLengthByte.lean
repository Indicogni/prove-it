-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FindLengthByte
Lesson 24-04: the last step of the canonicity proof needs a fact about bytes. Read a byte as a
number, then write that number back into a byte: is it the byte you started with? Which library
lemma says so? `exact?` searches the library for one.
-/
namespace FindLengthByte

/--
info: Try this:
  [apply] exact UInt8.ofNat_toNat
-/
#guard_msgs in
example (len : UInt8) : UInt8.ofNat len.toNat = len := by
  exact?

end FindLengthByte
