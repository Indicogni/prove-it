-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SearchLadder
Lesson 30-03: the search ladder on the chapter's inequality, at Mathlib scale. The same claim is
written three ways. On which ones does `exact?` find a lemma, and what does it print?
-/
namespace SearchLadder

/--
info: Try this:
  [apply] exact two_mul_le_add_sq a b
-/
#guard_msgs in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  exact?

/--
info: Try this:
  [apply] exact two_mul_le_add_sq a b
-/
#guard_msgs in
example (a b : ℝ) : a ^ 2 + b ^ 2 ≥ 2 * a * b := by
  exact?

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  exact?

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  rw [mul_comm]
  exact?

example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  rw [mul_comm] -- @at r1
  rw [← mul_assoc] -- @at r2
  exact two_mul_le_add_sq a b -- @at r3

end SearchLadder
