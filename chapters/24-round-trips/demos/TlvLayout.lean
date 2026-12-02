-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TlvLayout
Lesson 24-01's trunk: a TLV record (type, length, value) is a frame with one more byte in front,
the tag, which says what kind of value follows. Which byte is the length here, and does it count
the tag?
-/
namespace TlvLayout

/-- A TLV record: the tag byte, the value's length as one byte, then the value. -/
def encodeTlv (tag : UInt8) (value : List UInt8) : List UInt8 :=
  tag :: UInt8.ofNat value.length :: value

#eval encodeTlv 3 [7, 8] -- @at tlv378

#eval encodeTlv 1 [] -- @at tlvEmpty

#eval encodeTlv 3 [7, 8] ++ encodeTlv 1 [] -- @at tlvTwo

end TlvLayout
