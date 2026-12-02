-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrapAddProofs
Lesson 25-02's worked example: the three facts about `wrapAdd` that the ring buffer's proofs
lean on. A slot stays inside the array; two offsets below the capacity land on two different
slots; offset zero is the head itself. Before you step through `wrapAdd_inj`: how many cases do
two `if`s make, and which of them can happen at all?
-/
namespace WrapAddProofs

/-- `(i + n) % cap` with one comparison and no division, for `i < cap` and `n ≤ cap`. -/
def wrapAdd (cap i n : Nat) : Nat :=
  if i + n < cap then i + n else i + n - cap

/-- The slot `n` places after slot `i` is still a slot. -/
theorem wrapAdd_lt (cap i n : Nat) (hi : i < cap) (hn : n < cap) : wrapAdd cap i n < cap := by
  unfold wrapAdd -- @at l1
  split -- @at l2
  · omega -- @at l3
  · omega -- @at l4

/-- Two offsets below the capacity that land on the same slot are the same offset. Which of
the cases after the two splits need `ha` or `hb`? -/
theorem wrapAdd_inj (cap i a b : Nat) (ha : a < cap) (hb : b < cap)
    (h : wrapAdd cap i a = wrapAdd cap i b) : a = b := by
  unfold wrapAdd at h -- @at i1
  split at h <;> split at h -- @at i2
  · omega -- @at i3
  · omega -- @at i4
  · omega -- @at i5
  · omega -- @at i6

/-- Offset zero is the head. -/
theorem wrapAdd_zero (cap i : Nat) (hi : i < cap) : wrapAdd cap i 0 = i := by
  unfold wrapAdd -- @at z1
  split -- @at z2
  · omega -- @at z3
  · omega -- @at z4

end WrapAddProofs
