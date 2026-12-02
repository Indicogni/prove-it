-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CapCollision
Lesson 24-04: what the length cap buys the encoder. Equal frames carry equal payloads, whatever
their length: is that still true for a frame followed by more bytes? Try a payload of 256 zero
bytes against the empty payload followed by 256 zero bytes.
-/
namespace CapCollision

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Equal frames, no length cap. Are the payloads equal? -/
theorem encodeFrame_injective_nocap (p q : List UInt8) (h : encodeFrame p = encodeFrame q) :
    p = q := by
  injection h

#eval (encodeFrame (List.replicate 256 0) ++ []).length -- @at longStream

#eval encodeFrame (List.replicate 256 0) ++ [] == encodeFrame [] ++ List.replicate 256 0 -- @at collide

#eval (List.replicate 256 0 : List UInt8) == [] -- @at payloadsDiffer

end CapCollision
