-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Checksum8
Mixed item for chapter 23. A small network protocol ends every packet with an 8-bit additive
checksum: the sum of the payload's bytes, kept in one byte. You prove what that byte is as a
number, for every payload, and you show one corruption it cannot see: two bytes that arrive in the
wrong order. The file says nothing about how the checksum is sent or about stronger checks such
as CRCs.
-/
namespace Checksum8

/-- The checksum of a payload: its bytes added at 8 bits, so the sum wraps past 255. -/
def checksum : List UInt8 → UInt8
  | [] => 0
  | b :: bs => b + checksum bs

/-- The same sum in `Nat`, where nothing wraps. -/
def natSum : List UInt8 → Nat
  | [] => 0
  | b :: bs => b.toNat + natSum bs

-- >>> GAP g1 (mixed): the checksum, read as a number, is the true sum of the bytes modulo 256.
theorem checksum_toNat (bs : List UInt8) : (checksum bs).toNat = natSum bs % 256 := by
  induction bs with
  | nil => rfl
  | cons b bs ih =>
    simp only [checksum, natSum, UInt8.toNat_add, ih]
    omega
-- <<< GAP g1

-- >>> GAP g2 (mixed): the checksum cannot tell two bytes from the same two bytes swapped.
theorem checksum_order_blind : ∀ a b : UInt8, checksum [a, b] = checksum [b, a] := by
  intro a b
  simp only [checksum]
  grind
-- <<< GAP g2

/-- Witness: two different payloads, the bytes 1 and 2 in either order, with the same checksum. -/
theorem checksum_misses_swap : ∃ p q : List UInt8, p ≠ q ∧ checksum p = checksum q :=
  ⟨[1, 2], [2, 1], by decide, checksum_order_blind 1 2⟩

end Checksum8
