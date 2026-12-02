-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CanonicalSkipStuck
A teammate's frame decoder skips one byte after each payload, as if every frame ended in a
separator byte. The canonicity proof takes the decoder apart, puts the bytes back together, and
stops with one goal left. Which byte strings make that goal false?
-/
namespace CanonicalSkipStuck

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

/-- The teammate's decoder: read the payload exactly, then skip one byte, the "separator". -/
def decodeSkip : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes =>
    match takeExact len.toNat bytes with
    | some (payload, rest) => some (payload, rest.drop 1)
    | none => none

/-- When `takeExact` answers, the chunk has `n` items, and the chunk followed by the rest is the
input (lesson 24-03). -/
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

theorem decodeSkip_canonical (bytes payload rest : List UInt8)
    (h : decodeSkip bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
  cases bytes with
  | nil => contradiction
  | cons len bytes =>
    simp only [decodeSkip] at h
    split at h
    · rename_i p r heq
      injection h with hpair
      injection hpair with h1 h2
      subst h1 h2
      obtain ⟨hl, ha⟩ := takeExact_sound len.toNat bytes p r heq
      rw [encodeFrame, List.cons_append, hl, UInt8.ofNat_toNat, ← ha] -- @at last
    · contradiction

end CanonicalSkipStuck
