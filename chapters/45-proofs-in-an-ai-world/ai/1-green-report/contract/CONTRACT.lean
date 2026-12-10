-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
The contract a team handed to a coding agent for the scoreboard library of a game: the chapter 45
hook and AI item 45-ai1. A board is a list of scores. `total` and `above` are the team's own
definitions; `best`, the top score on the board, has `sorry` as its body, and so has every one of
the fourteen theorems. The agent writes the body of `best` and the proofs. It may not change a
definition, a statement or a name.
-/
namespace ScoreboardContract

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- The top score on the board. An empty board shows 0. The agent writes the body. -/
def best (xs : List Nat) : Nat := sorry

/-- An empty board has total 0. -/
theorem total_nil : total [] = 0 := sorry

/-- A new score adds to the total. -/
theorem total_cons (x : Nat) (xs : List Nat) : total (x :: xs) = x + total xs := sorry

/-- The total of two boards put together is the sum of their totals. -/
theorem total_append (xs ys : List Nat) : total (xs ++ ys) = total xs + total ys := sorry

/-- An empty board shows 0 as its top score. -/
theorem best_nil : best [] = 0 := sorry

/-- On a board with one score, that score is the top score. -/
theorem best_singleton (x : Nat) : best [x] = x := sorry

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := sorry

/-- The top score is at most the total. -/
theorem best_le_total (xs : List Nat) : best xs ≤ total xs := sorry

/-- A new score never lowers the top score. -/
theorem best_le_cons (x : Nat) (xs : List Nat) : best xs ≤ best (x :: xs) := sorry

/-- The top score of two boards put together is at most the sum of their top scores. -/
theorem best_append_le (xs ys : List Nat) : best (xs ++ ys) ≤ best xs + best ys := sorry

/-- No score is strictly above the top score. -/
theorem above_best (xs : List Nat) : above (best xs) xs = 0 := sorry

/-- No more scores are above a threshold than the board holds. -/
theorem above_le_length (t : Nat) (xs : List Nat) : above t xs ≤ xs.length := sorry

/-- Counting above a threshold on two boards put together adds the two counts. -/
theorem above_append (t : Nat) (xs ys : List Nat) :
    above t (xs ++ ys) = above t xs + above t ys := sorry

/-- A higher threshold never counts more scores. -/
theorem above_mono (t u : Nat) (xs : List Nat) (h : t ≤ u) : above u xs ≤ above t xs := sorry

/-- Every positive score is above 0, so a board of positive scores counts all of them. -/
theorem above_zero (xs : List Nat) (h : ∀ x ∈ xs, 0 < x) : above 0 xs = xs.length := sorry

end ScoreboardContract
