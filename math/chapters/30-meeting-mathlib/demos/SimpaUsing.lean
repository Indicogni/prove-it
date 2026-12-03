-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SimpaUsing
Lesson 30-05: one tactic for "simplify, then apply". `simpa using e` simplifies the goal and the
statement of `e` with the same lemmas. When does that close the goal, and what does the file no
longer say?
-/
namespace SimpaUsing

-- The cast inequality of the lesson, closed by the two-squares lemma.
example (m n : ℕ) : ((2 * m * n : ℕ) : ℝ) ≤ (m : ℝ) ^ 2 + (n : ℝ) ^ 2 := by
  simpa using two_mul_le_add_sq (m : ℝ) n -- @at s1

-- The `≥` goal of the lesson, closed by a hypothesis.
example (a b : ℝ) (h : b ≤ a) : a - b ≥ 0 := by
  simpa using h -- @at s2

end SimpaUsing
