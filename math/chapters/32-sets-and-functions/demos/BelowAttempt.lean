-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# BelowAttempt
Read-the-state item 32-01-st, a teammate's attempt: "`below n` is the set of numbers under `n`, so
3 is in `below 5`. I unfolded `below`, rewrote the membership, and now I cannot finish." Read the
state after each step. Which numbers are in this `below 5`?
-/
namespace BelowAttempt

/-- The numbers under `n`, as the teammate wrote it. -/
def below (n : ℕ) : Set ℕ := {n | n < n}

/-- The teammate's statement: 3 is in `below 5`. -/
theorem three_below_five : 3 ∈ below 5 := by
  unfold below -- @at b1
  rw [Set.mem_ofPred_eq] -- @at b2
  sorry

end BelowAttempt
