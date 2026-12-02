-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModelGap
Lesson 24-05: a frame service. The model decoder `decodeFrame` is proved canonical. The service's
handler reads one frame and answers with the payload's length. The file builds with no error and
no warning. A client sends a frame whose length byte promises five bytes and delivers two. What
does the service answer?
-/
namespace ModelGap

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

/-- The model: read one frame from the front of a stream. -/
def decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => takeExact len.toNat bytes

/-- The decoder the service runs, written for speed. -/
def decodeFast : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat, bytes.drop len.toNat)

/-- The service: read one frame and answer with the payload's length. -/
def handle (bytes : List UInt8) : Option Nat :=
  (decodeFast bytes).map (fun r => r.1.length)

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

theorem decodeFrame_canonical (bytes payload rest : List UInt8)
    (h : decodeFrame bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
  cases bytes with
  | nil => contradiction
  | cons len bytes =>
    simp only [decodeFrame] at h
    obtain ⟨hl, ha⟩ := takeExact_sound len.toNat bytes payload rest h
    rw [encodeFrame, List.cons_append, ha, hl, UInt8.ofNat_toNat]

#eval handle [5, 7, 8] -- @at handleShort

#eval decodeFrame [5, 7, 8] -- @at modelShort

#eval decodeFrame ([5, 7, 8] ++ [9, 10, 11]) -- @at modelLater

end ModelGap
