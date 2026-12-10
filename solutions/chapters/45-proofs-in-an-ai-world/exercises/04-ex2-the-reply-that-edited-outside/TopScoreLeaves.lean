-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopScoreLeaves
Core (code) for lesson 45-04: the skeleton you handed to an assistant. The definition of `best`
and every statement are yours. The main theorem is already proved from its two lemmas, so the plan
is checked. The two lemmas are the leaves, and their proofs are the only regions that are open.
-/
namespace TopScoreLeaves

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := by
  -- >>> GAP g1 (core): induction on the board; at a new score, the `if` of `best` decides.
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    cases h with
    | head => grind [best]
    | tail _ hm =>
      have := ih hm
      grind [best]
  -- <<< GAP g1

/-- The top score is one of the scores (on a board that has a score). -/
theorem best_mem (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs := by
  -- >>> GAP g2 (core): induction on the board; the rest of the board may be empty.
  induction xs with
  | nil => exact absurd rfl h
  | cons y ys ih =>
    cases ys with
    | nil => simp [best]
    | cons z zs =>
      have hz := ih (by simp)
      grind [best]
  -- <<< GAP g2

/-- The main theorem: on a board with a score, the top score is one of the scores, and every
score is at most it. -/
theorem best_is_max (xs : List Nat) (h : xs ≠ []) :
    best xs ∈ xs ∧ ∀ x ∈ xs, x ≤ best xs :=
  ⟨best_mem xs h, fun x hx => le_best xs x hx⟩

/-- The main theorem applied to one board, so its hypothesis can hold. -/
theorem best_is_max_witness :
    best [3, 7, 5] ∈ [3, 7, 5] ∧ ∀ x ∈ [3, 7, 5], x ≤ best [3, 7, 5] :=
  best_is_max [3, 7, 5] (by decide)

end TopScoreLeaves
