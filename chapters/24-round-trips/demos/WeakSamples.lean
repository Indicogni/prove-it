-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WeakSamples
Lesson 24-01. The two whole-buffer decoders of the frame format on the byte strings that
`WeakAccepts` leaves out: the empty buffer, a lone zero byte, and the encoding of `[7, 8]` read by
the exact decoder. Which of them is a frame?
-/
namespace WeakSamples

/-- Read the length byte, then the payload bytes. -/
def decodeLoose : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

/-- Read the length byte, and accept only a buffer that holds exactly that many bytes after it. -/
def decodeExact : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => if bytes.length = len.toNat then some bytes else none

#eval decodeLoose [] -- @at looseEmpty

#eval decodeExact [] -- @at exactEmpty

#eval decodeLoose [0] -- @at looseZero

#eval decodeExact [0] -- @at exactZero

#eval decodeExact [2, 7, 8] -- @at exactEncoding

end WeakSamples
