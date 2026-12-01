-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RingSlot
A ring buffer whose size comes from a configuration value `cap`, and the configuration says
`cap = 8`. A `Slot size` is a position in the buffer: an index with a proof that it is below
`size`. The proof first rewrites a plain equation forward, then rewrites the goal, not the slot.
It says nothing about what the buffer stores or how the index wraps round.
-/
namespace RingSlot

/-- A position in a buffer with `size` places: an index together with a proof that it is in range.
The type mentions the number `size`, so `Slot 8` and `Slot size` are different types. -/
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size

/-- The buffer's size is the configured capacity, and the capacity is 8: every slot's index is
below 8. -/
theorem index_lt_eight (cap size : Nat) (hcap : cap = 8) (h : size = cap) (s : Slot size) :
    s.index < 8 := by
  rw [hcap] at h -- @at b1 -- @safe
  rw [← h] -- @at b2 -- @safe
  exact s.inRange -- @at b3 -- @safe

end RingSlot
