-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StreamRoundTrip
Lesson 24-02: the stream round trip of the frame codec. Decode one frame from a stream that holds
the frame and then any bytes at all: do you get the payload and those bytes back, unchanged? Then
read frames one after another: which `rest` does each step hand to the frame lemma? The file says
nothing about short frames, junk bytes or payloads of 256 bytes or more.
-/
namespace StreamRoundTrip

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

/-- A length below 256 survives the trip through one byte: the remainder rule, then `n % 256 = n`
because `n < 256`. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n :=
  UInt8.toNat_ofNat'.trans (Nat.mod_eq_of_lt h)

/-- Reading exactly as many items as `xs` holds, from `xs` followed by anything, gives `xs` and
that anything. Written here as a term, by recursion on `xs`; lesson 24-03 proves it step by step
with tactics. -/
theorem takeExact_append {α : Type} : (xs rest : List α) →
    takeExact xs.length (xs ++ rest) = some (xs, rest)
  | [], _ => rfl
  | x :: xs, rest => congrArg
      (fun o => match o with
        | some (chunk, rest) => some (x :: chunk, rest)
        | none => none)
      (takeExact_append xs rest)

/-- The stream round trip: one frame, then any bytes `rest`. What does the decoder return? -/
theorem decodeFrame_encodeFrame (payload rest : List UInt8) (h : payload.length < 256) :
    decodeFrame (encodeFrame payload ++ rest) = some (payload, rest) := by
  show decodeFrame (UInt8.ofNat payload.length :: (payload ++ rest)) = some (payload, rest) -- @at f1
  simp only [decodeFrame] -- @at f2
  rw [toNat_lenByte payload.length h] -- @at f3
  exact takeExact_append payload rest -- @at f4

/-- Frames back to back, read one after another. At the step for the first frame, which bytes
follow it? -/
theorem decodeN_encodeAll (ps : List (List UInt8)) (rest : List UInt8)
    (h : ∀ p ∈ ps, p.length < 256) :
    decodeN ps.length (encodeAll ps ++ rest) = some (ps, rest) := by
  induction ps with -- @at n1
  | nil => rfl -- @at n2
  | cons p ps ih =>
    have hp : p.length < 256 := h p (List.mem_cons.mpr (Or.inl rfl)) -- @at n3
    have ih' := ih (fun q hq => h q (List.mem_cons.mpr (Or.inr hq))) -- @at n4
    clear ih h -- @at n5
    simp only [List.length_cons, encodeAll, List.append_assoc] -- @at n6
    simp only [decodeN] -- @at n7
    rw [decodeFrame_encodeFrame p _ hp] -- @at n8
    simp only [ih'] -- @at n9

end StreamRoundTrip
