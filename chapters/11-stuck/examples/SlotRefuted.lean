-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SlotRefuted
Lesson 11-02: the ring buffer claim of lesson 11-01, refuted at one input. What is special about
the input, and what hypothesis does the corrected statement need?
-/
namespace SlotRefuted

/-- The slot after `cursor` in a ring buffer with `capacity` slots: one step on, wrapping round. -/
def nextSlot (cursor capacity : Nat) : Nat :=
  (cursor + 1) % capacity

/-- "The next slot is always a valid slot number" is false. -/
theorem not_nextSlot_lt :
    ¬ ∀ cursor capacity : Nat, nextSlot cursor capacity < capacity := by
  intro h -- @at s1
  exact absurd (h 0 0) (by decide) -- @at s2

end SlotRefuted
