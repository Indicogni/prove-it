-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotStuck
Lesson 11-01, "Same message, two verdicts": the ring buffer's promise, handed to `omega` after
one unfold. Which pieces does `omega`'s message name, and do they let you read off an input?
-/
namespace SlotStuck

/-- The slot after `cursor` in a ring buffer with `capacity` slots: one step on, wrapping round. -/
def nextSlot (cursor capacity : Nat) : Nat :=
  (cursor + 1) % capacity

/-- The next slot is always a valid slot number. -/
theorem nextSlot_lt (cursor capacity : Nat) : nextSlot cursor capacity < capacity := by
  unfold nextSlot
  omega

end SlotStuck
