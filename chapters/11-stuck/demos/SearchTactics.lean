-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @version-scoped
/-!
# SearchTactics
Lesson 11-03: the four search tactics, each on a goal from the chapter, with the message it
prints pinned below it. What does each one search for, and what does it hand back?
-/
namespace SearchTactics

/-- The slot after `cursor` in a ring buffer with `capacity` slots: one step on, wrapping round. -/
def nextSlot (cursor capacity : Nat) : Nat :=
  (cursor + 1) % capacity

/--
info: Try this:
  [apply] exact Nat.mod_lt (cursor + 1) h
-/
#guard_msgs in
theorem nextSlot_lt (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  unfold nextSlot
  exact?

/--
info: Try this:
  [apply] rw [List.length_append]
  -- no goals
-/
#guard_msgs in
theorem length_append_example (xs ys : List Nat) :
    (xs ++ ys).length = xs.length + ys.length := by
  rw?

/--
info: Try this:
  [apply] refine Nat.dvd_mul_right_of_dvd ?_ (n + 1)
  -- Remaining subgoals:
  -- ⊢ 2 ∣ n
---
info: Try this:
  [apply] refine Nat.dvd_mul_left_of_dvd ?_ n
  -- Remaining subgoals:
  -- ⊢ 2 ∣ n + 1
-/
#guard_msgs (substring := true) in
example (n : Nat) : 2 ∣ n * (n + 1) := by
  apply?

/--
info: Try this:
  [apply] exact And.casesOn h fun hp hq => ⟨hq, hp⟩
-/
#guard_msgs in
theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  show_term
    obtain ⟨hp, hq⟩ := h
    exact ⟨hq, hp⟩

end SearchTactics
