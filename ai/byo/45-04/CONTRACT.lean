-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
The contract for the optional bring-your-own-assistant exercise of lesson 45-04: the tightened
scoreboard contract, as a skeleton. A board is a list of scores. The top score `best` has `sorry`
as its body; three lemmas say what a top score is; the main theorem is already proved from two of
them, so the plan is checked; a witness applies the main theorem to one board.

You own this file. Hand it to an assistant with `ai/prompts/45-04.txt`; the assistant writes the
body of `best` and the proofs of the three lemmas, and may not change a definition, a statement, a
name or a check. Then judge its reply with
`./prove ai-check <reply> --against ai/byo/45-04/CONTRACT.lean`.
-/
namespace TopScoreContract

/-- The top score on the board: the largest score, 0 for an empty board. The assistant writes the
body. -/
def best (xs : List Nat) : Nat := sorry

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := sorry

/-- The top score is one of the scores (on a board that has a score). -/
theorem best_mem (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs := sorry

/-- The top score is at most any bound of every score. -/
theorem best_le (xs : List Nat) (m : Nat) (h : ∀ x ∈ xs, x ≤ m) : best xs ≤ m := sorry

/-- The main theorem: on a board with a score, the top score is one of the scores, and every
score is at most it. Proved from the lemmas; the assistant does not touch it. -/
theorem best_is_max (xs : List Nat) (h : xs ≠ []) :
    best xs ∈ xs ∧ ∀ x ∈ xs, x ≤ best xs :=
  ⟨best_mem xs h, fun x hx => le_best xs x hx⟩

/-- The main theorem applied to one board, so its hypothesis can hold. -/
theorem best_is_max_witness :
    best [3, 7, 5] ∈ [3, 7, 5] ∧ ∀ x ∈ [3, 7, 5], x ≤ best [3, 7, 5] :=
  best_is_max [3, 7, 5] (by decide)

end TopScoreContract
