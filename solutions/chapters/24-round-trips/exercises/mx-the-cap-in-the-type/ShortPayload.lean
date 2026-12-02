-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShortPayload
Mixed item for chapter 24. Every frame theorem so far carries the length cap as a hypothesis, and
something at each call site has to supply it. Here the cap lives in the payload's type instead: a
value of `{p : List UInt8 // p.length < 256}` is a byte string together with a proof that it fits.
Can the stream round trip then drop its hypothesis? The file says nothing about payloads of 256
bytes or more, which this type cannot hold.
-/
namespace ShortPayload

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

/-- A payload of `n` zero bytes. -/
def zeros : Nat → List UInt8
  | 0 => []
  | n + 1 => 0 :: zeros n

/-- A length below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

/-- Reading exactly as many items as `xs` holds, from `xs` followed by anything, gives `xs` and
that anything. -/
theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.length_cons, List.cons_append, takeExact, ih]

/-- `zeros n` has `n` bytes. -/
theorem length_zeros (n : Nat) : (zeros n).length = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [zeros, List.length_cons, ih]

/-- The stream round trip for a payload that carries its own cap. Which hypothesis did the
other frame theorems need, and where is it now? -/
-- >>> GAP g1 (mixed): the frame of p.val, then rest, decodes to p.val and rest.
theorem decodeFrame_encodeShort (p : {p : List UInt8 // p.length < 256}) (rest : List UInt8) :
    decodeFrame (encodeFrame p.val ++ rest) = some (p.val, rest) := by
  obtain ⟨payload, h⟩ := p
  show takeExact _ (payload ++ rest) = _
  rw [toNat_lenByte payload.length h]
  exact takeExact_append payload rest
-- <<< GAP g1

/-- Witness: the type holds a payload as long as a frame allows, 255 zero bytes, and the theorem
applies to it. The `apply` line is supplied; you prove that the payload fits. -/
theorem decodeFrame_encodeShort_witness :
    decodeFrame (encodeFrame (zeros 255) ++ [9]) = some (zeros 255, [9]) := by
  apply decodeFrame_encodeShort ⟨zeros 255, ?_⟩ [9]
  -- >>> GAP g2 (mixed): 255 zero bytes are fewer than 256.
  rw [length_zeros]
  omega
  -- <<< GAP g2

end ShortPayload
