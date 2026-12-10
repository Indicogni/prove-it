-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopScorePlan
Stage 1 of lesson 45-04's development: the skeleton you hand to an assistant. The definition of
`best` is yours and complete; every theorem is stated and has `sorry` as its proof. Lean checks
that each statement is well formed before any proof exists. Which statement do you prove first?
-/
namespace TopScorePlan

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := by
  sorry

/-- The top score is one of the scores (on a board that has a score). -/
theorem best_mem (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs := by
  sorry

/-- The top score is at most any bound of every score. -/
theorem best_le (xs : List Nat) (m : Nat) (h : ∀ x ∈ xs, x ≤ m) : best xs ≤ m := by
  sorry

/-- The main theorem: on a board with a score, the top score is one of the scores, and every
score is at most it. -/
theorem best_is_max (xs : List Nat) (h : xs ≠ []) :
    best xs ∈ xs ∧ ∀ x ∈ xs, x ≤ best xs := by
  sorry -- @at p1

end TopScorePlan
