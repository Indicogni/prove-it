-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TakeDecoder
Lesson 24-04: a teammate's stream decoder, built on `List.take` and `List.drop` instead of
`takeExact`. Its stream round trip is proved below. What does it make of a frame whose length
byte promises more bytes than arrive?
-/
namespace TakeDecoder

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- Read one frame from the front of a stream: its payload and the bytes after it. -/
def decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => takeExact len.toNat bytes

/-- The teammate's stream decoder: take the payload, drop it, return both. -/
def decodeTake : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat, bytes.drop len.toNat)

/-- A length below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

theorem decodeTake_encodeFrame (payload rest : List UInt8) (h : payload.length < 256) :
    decodeTake (encodeFrame payload ++ rest) = some (payload, rest) := by
  simp only [encodeFrame, List.cons_append, decodeTake, toNat_lenByte payload.length h,
    List.take_left' rfl, List.drop_left' rfl]

#eval decodeTake [2, 7, 8] -- @at takeFull

#eval decodeTake [5, 7, 8] -- @at takeShort

#eval decodeFrame [5, 7, 8] -- @at frameShort

#eval encodeFrame [7, 8] ++ [] -- @at encode78

#eval encodeFrame [7] ++ [9] -- @at sampleStream

#eval decodeFrame (encodeFrame [7] ++ [9]) -- @at sampleStreamDecoded

#eval decodeFrame ([7] ++ [9]) -- @at sampleGlued

#eval decodeFrame [1, 7] -- @at frameNoRest

#eval decodeFrame [1, 7, 9] -- @at frameWithRest

theorem decodeTake_not_canonical :
    ¬ ∀ bytes payload rest, decodeTake bytes = some (payload, rest) →
      bytes = encodeFrame payload ++ rest := by
  intro h
  have h578 := h [5, 7, 8] [7, 8] [] (by decide)
  contradiction

end TakeDecoder
