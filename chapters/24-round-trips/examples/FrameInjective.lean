-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FrameInjective
Lesson 24-04: can two different (payload, rest) pairs write the same stream? The proof below uses
only the stream round trip of lesson 24-02, applied to both sides of an equation. The file says
nothing about byte strings no encoder wrote.
-/
namespace FrameInjective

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

/-- A length below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat']
  omega

/-- Reading exactly as many items as `xs` holds, from `xs` followed by anything, gives `xs` and
that anything. (Lesson 24-03 proves it step by step.) -/
theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.length_cons, List.cons_append, takeExact, ih]

/-- The stream round trip of lesson 24-02. -/
theorem decodeFrame_encodeFrame (payload rest : List UInt8) (h : payload.length < 256) :
    decodeFrame (encodeFrame payload ++ rest) = some (payload, rest) := by
  show decodeFrame (UInt8.ofNat payload.length :: (payload ++ rest)) = some (payload, rest)
  simp only [decodeFrame]
  rw [toNat_lenByte payload.length h]
  exact takeExact_append payload rest

/-- Two frames, each followed by some bytes, give the same stream. Must the payloads be equal?
And the bytes after them? -/
theorem encodeFrame_append_inj (p q r s : List UInt8) (hp : p.length < 256)
    (hq : q.length < 256) (h : encodeFrame p ++ r = encodeFrame q ++ s) : p = q ∧ r = s := by
  have hd := congrArg decodeFrame h -- @at i1
  rw [decodeFrame_encodeFrame p r hp, decodeFrame_encodeFrame q s hq] at hd -- @at i2
  injection hd with hd -- @at i3
  injection hd with hpq hrs -- @at i4
  exact ⟨hpq, hrs⟩ -- @at i5

/-- Two equal frames. Do they carry the same payload? -/
theorem encodeFrame_injective (p q : List UInt8) (hp : p.length < 256) (hq : q.length < 256)
    (h : encodeFrame p = encodeFrame q) : p = q := by
  have hr : encodeFrame p ++ [] = encodeFrame q ++ [] := by -- @at j1
    rw [h] -- @at j2
  exact (encodeFrame_append_inj p q [] [] hp hq hr).1 -- @at j3

end FrameInjective
