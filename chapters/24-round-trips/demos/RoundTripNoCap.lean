-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoundTripNoCap
Lesson 24-03's first error. The stream round trip again, with the hypothesis about the payload's
length left out. The proof starts with the step every frame proof needs: the length byte read
back as a number.
-/
namespace RoundTripNoCap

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

theorem decodeFrame_encodeFrame (payload rest : List UInt8) :
    decodeFrame (encodeFrame payload ++ rest) = some (payload, rest) := by
  have hlen : (UInt8.ofNat payload.length).toNat = payload.length := by
    simp only [UInt8.toNat_ofNat']
    omega
  sorry

end RoundTripNoCap
