-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FoldAgrees
Exercise 45-04-ex2's assistant replaced the team's `best` with a fold with `max` and wrote that
the fold "computes the same top score". Is that claim true on every board? Here it is a theorem,
with its proof: the work the reply did not do.
-/
namespace FoldAgrees

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- The assistant's top score: a fold with `max`, starting from 0. -/
def bestFold (xs : List Nat) : Nat := xs.foldr max 0

/-- The two definitions agree on every board. -/
theorem best_eq_bestFold (xs : List Nat) : best xs = bestFold xs := by
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    simp only [best, bestFold, List.foldr] at *
    rw [← ih]
    grind

end FoldAgrees
