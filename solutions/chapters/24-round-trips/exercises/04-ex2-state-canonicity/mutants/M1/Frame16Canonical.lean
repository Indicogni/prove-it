-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Frame16Canonical
Core for lesson 24-04. Frames with a two-byte length header arrive on a stream. You write
`Canonical dec`, canonicity as a statement about any stream decoder `dec`: every byte string it
accepts is a frame of the payload it returned, followed by the rest it returned. Then you prove
it for `decodeFrame16`. The check runs your statement on wrong versions of `decodeFrame16`: it
must be false for each of them. The file says nothing about the round trip or about payloads of
65536 bytes or more.
-/
namespace Frame16Canonical

/-- A number below 65536 as two bytes, high byte first (big-endian). -/
def encodeU16 (n : Nat) : List UInt8 :=
  [UInt8.ofNat (n / 256), UInt8.ofNat (n % 256)]

/-- Read two bytes, high byte first, as a number, and the bytes after them. -/
def decodeU16 : List UInt8 → Option (Nat × List UInt8)
  | hi :: lo :: rest => some (hi.toNat * 256 + lo.toNat, rest)
  | _ => none

/-- Read exactly `n` items from the front of `xs`: the items and what follows them, or `none`
when fewer than `n` remain. -/
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none

/-- A frame with a two-byte length header. Payloads of 65536 bytes or more do not fit. -/
def encodeFrame16 (payload : List UInt8) : List UInt8 :=
  encodeU16 payload.length ++ payload

/-- Read the two-byte header, then exactly that many payload bytes. -/
def decodeFrame16 (bytes : List UInt8) : Option (List UInt8 × List UInt8) :=
  match decodeU16 bytes with
  | none => none
  | some (len, rest) => some (rest.take len, rest.drop len)

/-- A few byte strings to try a statement on with `./prove mutate`. The check uses its own list. -/
def inputs : List (List UInt8) :=
  [[], [0, 1, 7], [0, 1, 7, 9], [0, 3, 7, 8], [1, 7]]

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

/-- Canonicity of the header: whatever `decodeU16` accepts is the header of the number it
returned, followed by the rest it returned. -/
theorem decodeU16_canonical (bytes : List UInt8) (n : Nat) (rest : List UInt8)
    (h : decodeU16 bytes = some (n, rest)) : bytes = encodeU16 n ++ rest := by
  cases bytes with
  | nil => contradiction
  | cons hi bytes =>
    cases bytes with
    | nil => contradiction
    | cons lo bytes =>
      simp only [decodeU16] at h
      injection h with hpair
      injection hpair with h1 h2
      subst h1 h2
      have hhi := UInt8.toNat_lt hi
      have hlo := UInt8.toNat_lt lo
      have e1 : (hi.toNat * 256 + lo.toNat) / 256 = hi.toNat := by omega
      have e2 : (hi.toNat * 256 + lo.toNat) % 256 = lo.toNat := by omega
      simp only [encodeU16, List.cons_append, List.nil_append, e1, e2, UInt8.ofNat_toNat]

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

-- >>> GAP s1 (core): every byte string dec accepts is the frame of its payload, then its rest.
def Canonical (dec : List UInt8 → Option (List UInt8 × List UInt8)) : Prop :=
  ∀ bytes, ∀ r ∈ dec bytes, bytes = encodeFrame16 r.1 ++ r.2
-- <<< GAP s1

-- >>> GAP g1 (core): decodeFrame16 meets your statement.
theorem canonical_decodeFrame16 : Canonical decodeFrame16 := by
  intro bytes r hr
  unfold decodeFrame16 at hr
  split at hr
  · contradiction
  · rename_i len rest hu
    obtain ⟨hl, ha⟩ := takeExact_sound len rest r.1 r.2 hr
    rw [decodeU16_canonical bytes len rest hu, ← ha, ← hl, encodeFrame16, List.append_assoc]
-- <<< GAP g1

end Frame16Canonical
