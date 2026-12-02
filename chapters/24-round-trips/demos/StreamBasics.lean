-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StreamBasics
Lesson 24-02: frames arrive back to back on one stream. Two whole-buffer decoders from 24-01 and a
stream decoder that also returns the bytes after the frame. What does each one make of two frames
in a row? And what does `takeExact` do that `List.take` does not?
-/
namespace StreamBasics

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

/-- Frames back to back. -/
def encodeAll : List (List UInt8) → List UInt8
  | [] => []
  | p :: ps => encodeFrame p ++ encodeAll ps

/-- Read `n` frames, one after another. -/
def decodeN : Nat → List UInt8 → Option (List (List UInt8) × List UInt8)
  | 0, bytes => some ([], bytes)
  | n + 1, bytes =>
    match decodeFrame bytes with
    | none => none
    | some (p, rest) =>
      match decodeN n rest with
      | none => none
      | some (ps, rest') => some (p :: ps, rest')

#eval encodeFrame [1, 2] ++ encodeFrame [3] -- @at twoFramesBytes

#eval decodeLoose (encodeFrame [1, 2] ++ encodeFrame [3]) -- @at looseTwo

#eval decodeExact (encodeFrame [1, 2] ++ encodeFrame [3]) -- @at exactTwo

#eval decodeFrame (encodeFrame [1, 2] ++ encodeFrame [3]) -- @at frameTwo

#eval decodeN 2 (encodeFrame [1, 2] ++ encodeFrame [3]) -- @at decodeTwo

#eval encodeAll [[1, 2], [3], []] -- @at encodeAllThree

#eval decodeN 3 (encodeAll [[1, 2], [3], []] ++ [9, 9]) -- @at decodeThree

#eval takeExact 2 [7, 8, 9] -- @at takeExactTwo

#eval takeExact 1 [8, 9] -- @at takeExactOne

#eval takeExact 0 [9] -- @at takeExactZero

#eval takeExact 5 [7, 8] -- @at takeExactShort

#eval [7, 8].take 5 -- @at listTakeShort

end StreamBasics
