-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpNumerals
Lesson 10-01. Does `simp only` with an empty list compute `2 + 3`? Does a bare `simp`? And when a
`simp only` step leaves `0 + 1` on one side and `1` on the other, why does the goal close? Does the
same check close `n + 0 = n`, or a goal about a definition of your own?
-/
namespace SimpNumerals

/-- A definition of our own: one more than its input. -/
def g (n : Nat) : Nat := n + 1

/-- error: `simp` made no progress -/
#guard_msgs in
example (f : Nat → Nat) (h : f 5 = 0) : f (2 + 3) = 0 := by
  simp only []

/-- A bare `simp` on the same goal. What is left for `exact h`? -/
theorem bare_simp (f : Nat → Nat) (h : f 5 = 0) : f (2 + 3) = 0 := by
  simp -- @at n1
  exact h -- @at n2

/-- No lemma in the list, and still the goal closes: the two sides compute to the same number. -/
theorem same_number (n : Nat) : n + (0 + 1) = n + 1 := by
  simp only []

/-- error: `simp` made no progress -/
#guard_msgs in
example (n : Nat) : n + 0 = n := by
  simp only []

/-- error: `simp` made no progress -/
#guard_msgs in
example : g 2 = 3 := by
  simp only []

end SimpNumerals
