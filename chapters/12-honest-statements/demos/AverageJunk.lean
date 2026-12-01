-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AverageJunk
The average of a list of scores, rounded down. What is the average of no scores? Then a claim a
reviewer would accept at a glance: if every score is at least 5, the average is at least 5. Is it
true for every list?
-/
namespace AverageJunk

/-- The sum of the scores divided by how many there are. -/
def averageOf (xs : List Nat) : Nat := xs.sum / xs.length

#eval averageOf [] -- @at avgEmpty

#eval averageOf [1, 2] -- @at avgOneTwo

theorem floor_claim_fails : ¬ ∀ xs : List Nat, (∀ x ∈ xs, 5 ≤ x) → 5 ≤ averageOf xs := by
  intro h
  have h0 := h [] (by decide)
  contradiction

end AverageJunk
