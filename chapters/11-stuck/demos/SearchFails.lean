-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @version-scoped
/-!
# SearchFails
Lesson 11-03: two goals on which `exact?` stops, and what changes when it succeeds. Is either
claim false? What did the search look for, and why does a lemma written by hand close a goal
that the search gave up on?
-/
namespace SearchFails

/-- The slot after `cursor` in a ring buffer with `capacity` slots: one step on, wrapping round. -/
def nextSlot (cursor capacity : Nat) : Nat :=
  (cursor + 1) % capacity

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  exact? -- @at f1

/-- The same folded goal, with a library lemma named by hand. -/
example (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  exact Nat.mod_lt _ h -- @at p1

/--
info: Try this:
  [apply] exact Nat.mod_lt (cursor + 1) h
-/
#guard_msgs in
example (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  unfold nextSlot -- @at u1
  exact? -- @at u2

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (n : Nat) : 2 ∣ n * (n + 1) := by
  exact? -- @at f2

/--
info: Try this:
  [apply] exact Nat.dvd_mul_right_of_dvd h (n + 1)
-/
#guard_msgs in
theorem even_product_of_left (n : Nat) (h : 2 ∣ n) : 2 ∣ n * (n + 1) := by
  exact?

/--
info: Try this:
  [apply] exact Nat.dvd_mul_left_of_dvd h n
-/
#guard_msgs in
theorem even_product_of_right (n : Nat) (h : 2 ∣ n + 1) : 2 ∣ n * (n + 1) := by
  exact?

end SearchFails
