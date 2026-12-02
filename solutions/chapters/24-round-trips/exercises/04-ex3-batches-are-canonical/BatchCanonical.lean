-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BatchCanonical
Stretch for lesson 24-04. A batch is `n` frames read one after another from a stream. Whatever
byte string `decodeN n` accepts, is it the batch's frames written back to back, followed by the
bytes the decoder handed back? `decodeFrame_canonical` answers the question for one frame. The
file says nothing about the length cap or about how many frames a stream holds.
-/
namespace BatchCanonical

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

/-- Canonicity of one frame. (Lesson 24-04 proves it step by step.) -/
theorem decodeFrame_canonical (bytes payload rest : List UInt8)
    (h : decodeFrame bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
  cases bytes with
  | nil => contradiction
  | cons len bytes =>
    simp only [decodeFrame] at h
    obtain ⟨hl, ha⟩ := takeExact_sound len.toNat bytes payload rest h
    rw [encodeFrame, List.cons_append, ha, hl, UInt8.ofNat_toNat]

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- `decodeN n` accepted `bytes` and returned the payloads `ps` and the bytes `rest` after them. -/
-- >>> GAP g1 (stretch): the bytes were the frames of ps, back to back, then rest.
theorem decodeN_canonical (n : Nat) (bytes : List UInt8) (ps : List (List UInt8))
    (rest : List UInt8) (h : decodeN n bytes = some (ps, rest)) :
    bytes = encodeAll ps ++ rest := by
  induction n generalizing bytes ps with
  | zero =>
    simp only [decodeN] at h
    injection h with hpair
    injection hpair with h1 h2
    subst h1 h2
    rfl
  | succ n ih =>
    simp only [decodeN] at h
    split at h
    · contradiction
    · rename_i p rest1 hf
      split at h
      · contradiction
      · rename_i ps' rest' hn
        injection h with hpair
        injection hpair with h1 h2
        subst h1 h2
        rw [encodeAll, List.append_assoc, ← ih rest1 ps' hn]
        exact decodeFrame_canonical bytes p rest1 hf
-- <<< GAP g1

/-- Witness for `decodeN_canonical`: two frames, `[7]` and the empty payload, then the byte 9. -/
theorem decodeN_canonical_witness : ([1, 7, 0, 9] : List UInt8) = encodeAll [[7], []] ++ [9] :=
  decodeN_canonical 2 [1, 7, 0, 9] [[7], []] [9] (by decide)

end BatchCanonical
