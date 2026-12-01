-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RingBack
Core item for lesson 11-03, code lens. A ring buffer steps back one slot, wrapping round, and a
key picks its slot by remainder. Both promises are library facts in disguise. Which ones, and
what must happen to the goal before the search can see them?
-/
namespace RingBack

/-- The slot before `cursor` in a ring buffer with `capacity` slots: one step back, wrapping
round from slot 0 to the last slot. Adding `capacity` first keeps the subtraction from stopping
at 0 when `cursor` is 0. With `capacity = 0` the buffer has no slots, and the answer means
nothing; the theorem below rules that case out. -/
def prevSlot (cursor capacity : Nat) : Nat :=
  (cursor + capacity - 1) % capacity

/-- The slot before any cursor is a real slot of a buffer that has at least one. -/
theorem prevSlot_lt (cursor capacity : Nat) (h : 0 < capacity) :
    prevSlot cursor capacity < capacity := by
  -- >>> GAP g1 (core): open prevSlot, then name the library fact about a remainder's size.
  unfold prevSlot
  exact Nat.mod_lt _ h
  -- <<< GAP g1

/-- A key's remainder is never larger than the key itself. -/
theorem bucket_le (key capacity : Nat) : key % capacity ≤ key := by
  -- >>> GAP g2 (core): one library fact; its name reads the goal left to right.
  exact Nat.mod_le key capacity
  -- <<< GAP g2

/-- Witness: `prevSlot_lt` at cursor 0 of a buffer with 4 slots, where the step back wraps
round; one `decide` for the hypothesis. -/
theorem prevSlot_lt_witness : prevSlot 0 4 < 4 :=
  prevSlot_lt 0 4 (by decide)

end RingBack
