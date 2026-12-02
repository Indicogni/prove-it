-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WeakRoundTrip
Lesson 24-01. The weak round trip for the exact whole-buffer decoder: decoding what `encodeFrame`
wrote gives the payload back, for every payload shorter than 256 bytes. Step through
`decodeExact_encodeFrame`: which step needs the hypothesis `h`, and what does it change?
The file says nothing about byte strings that `encodeFrame` never writes.
-/
namespace WeakRoundTrip

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Read the length byte, and accept only a buffer that holds exactly that many bytes after it. -/
def decodeExact : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => if bytes.length = len.toNat then some bytes else none

/-- A length below 256 survives the trip through one byte: the remainder rule, then `n % 256 = n`
because `n < 256`. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n :=
  UInt8.toNat_ofNat'.trans (Nat.mod_eq_of_lt h)

/-- Decoding what `encodeFrame` wrote gives the payload back. -/
theorem decodeExact_encodeFrame (payload : List UInt8) (h : payload.length < 256) :
    decodeExact (encodeFrame payload) = some payload := by
  rw [encodeFrame] -- @at w1
  rw [decodeExact] -- @at w2
  rw [toNat_lenByte payload.length h] -- @at w3
  exact ite_eq_left rfl -- @at w4

end WeakRoundTrip
