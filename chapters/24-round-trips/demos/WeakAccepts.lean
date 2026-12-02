-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WeakAccepts
Lesson 24-01: two whole-buffer decoders for the frame format (one length byte, then the payload),
and the round trip proved for each. Which byte strings does each one turn into `[7, 8]`?
-/
namespace WeakAccepts

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Read the length byte, then the payload bytes. -/
def decodeLoose : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

/-- Read the length byte, and accept only a buffer that holds exactly that many bytes after it. -/
def decodeExact : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => if bytes.length = len.toNat then some bytes else none

/-- A length below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

theorem decodeLoose_encodeFrame (payload : List UInt8) (h : payload.length < 256) :
    decodeLoose (encodeFrame payload) = some payload := by
  simp only [encodeFrame, decodeLoose, toNat_lenByte payload.length h, List.take_length]

theorem decodeExact_encodeFrame (payload : List UInt8) (h : payload.length < 256) :
    decodeExact (encodeFrame payload) = some payload := by
  simp only [encodeFrame, decodeExact, toNat_lenByte payload.length h]
  simp

#eval encodeFrame [7, 8] -- @at encode78

#eval decodeLoose [2, 7, 8] -- @at looseExact

#eval decodeLoose [2, 7, 8, 9] -- @at looseTrailing

#eval decodeLoose [5, 7, 8] -- @at looseShort

#eval decodeExact [2, 7, 8, 9] -- @at exactTrailing

#eval decodeExact [5, 7, 8] -- @at exactShort

/-- Five byte strings to try on each decoder. -/
def samples : List (List UInt8) := [[], [0], [2, 7, 8], [2, 7, 8, 9], [5, 7, 8]]

#eval (samples.filter (fun b => (decodeLoose b).isSome)).length -- @at looseCount

#eval (samples.filter (fun b => (decodeExact b).isSome)).length -- @at exactCount

/-- A byte string that is not the encoding of `[7, 8]` and still decodes to it. -/
theorem decodeLoose_accepts_other :
    ∃ bytes, bytes ≠ encodeFrame [7, 8] ∧ decodeLoose bytes = some [7, 8] :=
  ⟨[5, 7, 8], by decide, by decide⟩

end WeakAccepts
