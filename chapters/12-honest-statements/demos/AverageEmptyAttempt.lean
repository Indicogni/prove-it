-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AverageEmptyAttempt
A teammate tries to prove the average claim at the one input none of their tests used: the empty
list. After `unfold averageOf`, read the goal. What does its right side compute to? Can any proof
finish it, and what would the statement need so that it says what was meant?
-/
namespace AverageEmptyAttempt

/-- The sum of the scores divided by how many there are. -/
def averageOf (xs : List Nat) : Nat := xs.sum / xs.length

theorem floor_at_empty (h : ∀ x ∈ ([] : List Nat), 5 ≤ x) : 5 ≤ averageOf [] := by
  unfold averageOf -- @at s1
  sorry

end AverageEmptyAttempt
