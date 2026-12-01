-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BufferSlot
Core exercise (code lens) 07-03-ex2. A ring buffer hands out slots: a `Slot size` is an index with
a proof that the index is below `size`. Each theorem knows something about `size` from an
equation. The type of the slot mentions `size`, so rewriting the slot leaves the old one behind;
rewrite the goal instead. Nothing here models what the buffer stores or how its index wraps round.
-/
namespace BufferSlot

/-- A position in a buffer with `size` places: an index together with a proof that it is in range.
The type mentions the number `size`, so `Slot 16` and `Slot size` are different types. -/
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size

/-- The buffer has two halves of `half` places each. Every slot's index is below `2 * half`. -/
theorem slot_lt_of_size (size half : Nat) (h : size = 2 * half) (s : Slot size) :
    s.index < 2 * half := by
  -- >>> GAP g1 (core): make the goal mention `size`, then hand over the slot's own range proof.
  rw [← h]
  exact s.inRange
  -- <<< GAP g1

/-- The buffer has 16 places and `s` is at index 15: the slot after it would be the size itself. -/
theorem slot_last (size : Nat) (h : size = 16) (s : Slot size) (hs : s.index = 15) :
    s.index + 1 = size := by
  -- >>> GAP g2 (core): rewrite the goal with the two equations until both sides are numbers.
  rw [hs, h]
  -- <<< GAP g2

/-- Two concrete slots for the witnesses: index 3 of an 8-place buffer, index 15 of a 16-place
buffer. Each range proof is `decide`. -/
def slotThree : Slot 8 := ⟨3, by decide⟩

def slotFifteen : Slot 16 := ⟨15, by decide⟩

/-- Witnesses: each theorem applied to a concrete buffer and slot, one proof per hypothesis. -/
theorem slot_lt_of_size_witness : slotThree.index < 2 * 4 :=
  slot_lt_of_size 8 4 (by decide) slotThree

theorem slot_last_witness : slotFifteen.index + 1 = 16 :=
  slot_last 16 (by decide) slotFifteen (by decide)

end BufferSlot
