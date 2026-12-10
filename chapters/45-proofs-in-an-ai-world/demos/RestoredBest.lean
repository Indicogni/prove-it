-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RestoredBest
Exercise 45-04-ex2's assistant changed `best` to a fold with `max` and proved `le_best` for that
definition. Here the team's own `best` is back, and the assistant's proof of `le_best` is pasted
under it unchanged. Does the proof still fit the statement?
-/
namespace RestoredBest

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- Every score on the board is at most the top score: the assistant's proof, as it came back. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := by
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    cases h with
    | head => exact Nat.le_max_left x (best ys)
    | tail _ hm => exact Nat.le_trans (ih hm) (Nat.le_max_right y (best ys))

end RestoredBest
