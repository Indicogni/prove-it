-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SwapNamed
Read-the-state item 30-03-st: a teammate's attempt on the reordered inequality. They swapped `a`
and `b` by name, searched again, and the search failed again. Which goal did their rewrite leave,
and how far is it from the lemma's shape?
-/
namespace SwapNamed

/-- error: `exact?` could not close the goal. Try `apply?` to see partial suggestions. -/
#guard_msgs in
example (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  rw [mul_comm a b]
  exact?

/-- The teammate's attempt, stopped after their rewrite. -/
theorem swapped_by_name (a b : ℝ) : a * b * 2 ≤ a ^ 2 + b ^ 2 := by
  rw [mul_comm a b] -- @at n1
  sorry

end SwapNamed
