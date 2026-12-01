-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DaggerSlot
A `Slot size` is a position in a ring buffer with `size` places: an index, and a proof that the
index is below `size`. The buffer has 8 places (`h : size = 8`). The proof rewrites the slot with
`h`, then hands over the slot's own proof that its index is in range. Which `s` does the goal talk
about after the rewrite?
-/
namespace DaggerSlot

/-- A position in a buffer with `size` places: an index together with a proof that it is in range.
The type mentions the number `size`, so `Slot 8` and `Slot size` are different types. -/
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size

theorem index_lt_eight (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 := by
  rw [h] at s -- @at d1 -- @safe
  exact s.inRange -- @at d2 -- @safe

/-! The type of a slot names its buffer's size. Is a slot of a `size`-place buffer a slot of an
8-place buffer? -/

/--
error: Type mismatch
  s
has type
  Slot size
but is expected to have type
  Slot 8
-/
#guard_msgs in
example (size : Nat) (s : Slot size) : Slot 8 := s

end DaggerSlot
