-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LengthCapOverflow
Lesson 24-03: a payload of 256 bytes, one more than a length byte can count. What length byte
does `encodeFrame` write for it, and what does `decodeFrame` read back?
-/
namespace LengthCapOverflow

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

#eval (encodeFrame (List.replicate 255 7)).head? -- @at head255

#eval (encodeFrame (List.replicate 256 7)).head? -- @at head256

#eval (decodeFrame (encodeFrame (List.replicate 256 7))).map
  (fun r => (r.1.length, r.2.length)) -- @at decode256

end LengthCapOverflow
