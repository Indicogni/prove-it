-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FrameCanonical
Lesson 24-04: canonicity of the frame decoder. Whatever byte string `decodeFrame` accepts, is it a
frame followed by the bytes the decoder handed back? The proof takes the decoder apart and puts
the bytes back together. The file says nothing about the payload's length cap or about a decoder
that runs outside Lean.
-/
namespace FrameCanonical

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

/-- When `takeExact` answers, the chunk has `n` items, and the chunk followed by the rest is the
input. (Lesson 24-03 proves it step by step.) -/
theorem takeExact_sound {α : Type} (n : Nat) (xs chunk rest : List α)
    (h : takeExact n xs = some (chunk, rest)) : chunk.length = n ∧ chunk ++ rest = xs := by
  induction n generalizing xs chunk with
  | zero =>
    simp only [takeExact] at h
    injection h with hpair
    injection hpair with h1 h2
    subst h1 h2
    exact ⟨rfl, rfl⟩
  | succ n ih =>
    cases xs with
    | nil => contradiction
    | cons x tl =>
      simp only [takeExact] at h
      split at h
      · rename_i c r heq
        injection h with hpair
        injection hpair with h1 h2
        subst h1 h2
        obtain ⟨hl, ha⟩ := ih tl c heq
        rw [← ha]
        exact ⟨by rw [List.length_cons, hl], rfl⟩
      · contradiction

/-- The decoder accepted `bytes` and returned a payload and a rest. Were the bytes a frame of
that payload, followed by that rest? -/
theorem decodeFrame_canonical (bytes payload rest : List UInt8)
    (h : decodeFrame bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
  cases bytes with -- @at c1
  | nil => contradiction -- @at c2
  | cons len bytes =>
    simp only [decodeFrame] at h -- @at c3
    obtain ⟨hl, ha⟩ := takeExact_sound len.toNat bytes payload rest h -- @at c4
    rw [encodeFrame, List.cons_append] -- @at c5
    rw [ha] -- @at c6
    rw [hl] -- @at c7
    rw [UInt8.ofNat_toNat] -- @at c8

end FrameCanonical
