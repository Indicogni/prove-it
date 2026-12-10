-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SearchGoal
A goal from the scoreboard, proved one step at a time: every score is at most the total. At each
anchored step, a prover would have to propose the next tactic. Which step would you propose, and
what does Lean answer?
-/
namespace SearchGoal

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- Every score is at most the total. -/
example (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ total xs := by
  induction xs with -- @at s1
  | nil => cases h -- @at z1
  | cons y ys ih =>
    simp only [total] -- @at s2
    cases h with -- @at s3
    | head => omega -- @at s4
    | tail _ hm =>
      have hle := ih hm -- @at s5
      omega -- @at s6

end SearchGoal
