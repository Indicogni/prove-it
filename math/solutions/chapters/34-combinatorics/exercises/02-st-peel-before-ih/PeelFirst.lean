-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PeelFirst
Read-the-state item 34-02-st. A teammate's step case started with `rw [ih]`, and Lean refused that
line (`demos/IhTooEarlyAttempt.lean`). Read the message and the goal it prints, answer two
questions in `ANSWERS.toml`, then write the step case that works.
-/
namespace PeelFirst

/-- The even numbers `2, 4, …, 2 * (n + 1)` add up to `(n + 1) * (n + 2)`. The teammate's zero
case stays; the step is yours. -/
theorem sum_evens (n : ℕ) :
    ∑ i ∈ Finset.range (n + 1), (2 * i + 2) = (n + 1) * (n + 2) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    -- >>> GAP g1 (read-state): make the goal mention ih's sum, use ih, then finish the algebra.
    rw [Finset.sum_range_succ, ih]
    ring
    -- <<< GAP g1

end PeelFirst
