-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrongScores
Warm-up for lesson 45-02. Two wrong top scores for the scoreboard: the first score on the board,
and the largest score plus one. Each one meets some clause a contract might hold it to and fails
another. You prove the failures, each on one board you choose. The file says nothing about any
wrong top score other than these two.
-/
namespace WrongScores

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- A wrong top score: the first score on the board, 0 for an empty board. -/
def bestHead : List Nat → Nat
  | [] => 0
  | x :: _ => x

/-- A wrong top score: one more than the largest score. -/
def bestPlusOne (xs : List Nat) : Nat := best xs + 1

-- >>> GAP g1 (warm-up): the first score is not always at least every score on the board.
theorem kill_head : ¬ ∀ xs : List Nat, ∀ x ∈ xs, x ≤ bestHead xs := by
  intro h
  have h2 := h [1, 2] 2 (by decide)
  revert h2
  decide
-- <<< GAP g1

-- >>> GAP g2 (warm-up): the largest score plus one is not always one of the scores.
theorem kill_plus_one : ¬ ∀ xs : List Nat, xs ≠ [] → bestPlusOne xs ∈ xs := by
  intro h
  have h5 := h [5] (by decide)
  revert h5
  decide
-- <<< GAP g2

end WrongScores
