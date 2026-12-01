-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RecordAddress
The code half of lesson 07-05's two-handed pair, "the record address". A table stores records of
`size` bytes, one after another, starting at address `base`; record `i` starts at
`base + i * size`. The next record starts one `size` further on. Addresses here are natural
numbers with no upper limit: nothing in this file is about overflow or about a real memory.
-/
namespace RecordAddress

/-- Where record `i + 1` starts: one `size` after record `i`. Which reason does each link need? -/
theorem next_record (base i size : Nat) :
    base + (i + 1) * size = base + i * size + size := by
  calc base + (i + 1) * size -- @at r0 -- @choice
      = base + (i * size + 1 * size) := by
        rw [Nat.add_mul] -- @at r1 -- @safe
    _ = base + (i * size + size) := by
        rw [Nat.one_mul] -- @at r2 -- @safe
    _ = base + i * size + size := by
        rw [Nat.add_assoc] -- @at r3 -- @safe

/-- The same statement with `omega` on the last link, which is linear in `i * size`. -/
theorem next_record_omega (base i size : Nat) :
    base + (i + 1) * size = base + i * size + size := by
  calc base + (i + 1) * size -- @at o0 -- @choice
      = base + (i * size + 1 * size) := by
        rw [Nat.add_mul] -- @at o1 -- @safe
    _ = base + i * size + size := by
        omega -- @at o2 -- @safe

end RecordAddress
