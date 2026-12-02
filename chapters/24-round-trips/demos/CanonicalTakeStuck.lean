-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CanonicalTakeStuck
Lesson 24-04's error: the canonicity proof for the take-based decoder. Whatever it accepts
should be an encoding followed by the rest. The proof takes the decoder apart and puts the bytes
back together. Where does it stop, and what is left to show?
-/
namespace CanonicalTakeStuck

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- The teammate's stream decoder: take the payload, drop it, return both. -/
def decodeTake : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat, bytes.drop len.toNat)

theorem decodeTake_canonical (bytes payload rest : List UInt8)
    (h : decodeTake bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
  cases bytes with
  | nil => contradiction
  | cons len bytes =>
    simp only [decodeTake] at h
    injection h with hpair
    injection hpair with h1 h2
    subst h1 h2
    simp only [encodeFrame, List.cons_append, List.take_append_drop, List.length_take]

end CanonicalTakeStuck
