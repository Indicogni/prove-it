-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NoLargestReal
Lesson 30-01: no real number is larger than every real number. The statement starts with `¬`.
Before you step through the proof, predict what the goal looks like once the negation has been
moved inward, and what is left to prove after the witness is chosen.
-/
namespace NoLargestReal

/-- There is no largest real number: for every candidate `M`, some real number is larger. -/
theorem no_largest_real : ¬ ∃ M : ℝ, ∀ x : ℝ, x ≤ M := by
  push Not -- @at p1
  intro M -- @at p2
  use M + 1 -- @at p3
  exact lt_add_one M -- @at p4

/-- A real number that is not at most zero is positive: `push Not` works on a hypothesis too. -/
theorem pos_of_not_nonpos (x : ℝ) (h : ¬ x ≤ 0) : 0 < x := by
  push Not at h -- @at q1
  exact h -- @at q2

end NoLargestReal
