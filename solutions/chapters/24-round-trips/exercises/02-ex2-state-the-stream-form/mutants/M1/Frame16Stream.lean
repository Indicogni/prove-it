-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Frame16Stream
Core for lesson 24-02. Frames with a two-byte length header arrive back to back on a stream. You
write `StreamRoundTrip dec`, the stream round trip as a statement about any stream decoder `dec`,
and prove it for `decodeFrame16`. The check then runs your statement on wrong versions of
`decodeFrame16`: it must be false for each of them. The file says nothing about short frames,
junk bytes or payloads of 65536 bytes or more.
-/
namespace Frame16Stream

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
  | some (len, rest) =>
    match takeExact len rest with
    | some (chunk, _) => some (chunk, [])
    | none => none

/-- The header round trip: a number below 65536, then any bytes. (The Warm-up, 24-02-ex1, asks
you to prove it.) -/
theorem decodeU16_encodeU16 (n : Nat) (rest : List UInt8) (h : n < 65536) :
    decodeU16 (encodeU16 n ++ rest) = some (n, rest) := by
  simp only [decodeU16, encodeU16, List.cons_append, List.nil_append, UInt8.toNat_ofNat',
    Nat.reducePow, Nat.dvd_refl, Nat.mod_mod_of_dvd, Option.some.injEq, Prod.mk.injEq, and_true]
  omega

/-- Reading exactly as many items as `xs` holds, from `xs` followed by anything, gives `xs` and
that anything. (Lesson 24-03 proves it step by step.) -/
theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.length_cons, List.cons_append, takeExact, ih]

-- >>> GAP s1 (core): dec reads back every frame that fits, and hands back whatever follows it.
def StreamRoundTrip (dec : List UInt8 → Option (List UInt8 × List UInt8)) : Prop :=
  ∀ c : List UInt8 × List UInt8, c.1.length < 65536 → dec (encodeFrame16 c.1 ++ c.2) = some (c.1, c.2)
-- <<< GAP s1

-- >>> GAP g1 (core): decodeFrame16 meets your statement.
theorem streamRoundTrip_decodeFrame16 : StreamRoundTrip decodeFrame16 := by
  intro c h
  simp only [decodeFrame16, encodeFrame16, List.append_assoc, decodeU16_encodeU16 _ _ h,
    takeExact_append]
-- <<< GAP g1

end Frame16Stream
