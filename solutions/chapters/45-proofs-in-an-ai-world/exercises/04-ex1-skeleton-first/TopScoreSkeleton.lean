-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopScoreSkeleton
Warm-up for lesson 45-04: the top-down step of a skeleton. The definition and the two lemmas are
written and proved for you. The main theorem is stated; its proof is yours, and it must come from
the two lemmas, by name.
-/
namespace TopScoreSkeleton

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := by
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    cases h with
    | head => grind [best]
    | tail _ hm =>
      have := ih hm
      grind [best]

/-- The top score is one of the scores (on a board that has a score). -/
theorem best_mem (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs := by
  induction xs with
  | nil => exact absurd rfl h
  | cons y ys ih =>
    cases ys with
    | nil => simp [best]
    | cons z zs =>
      have hz := ih (by simp)
      grind [best]

/-- The main theorem: on a board with a score, every score is at most the top score, and some
score on the board is the top score. -/
theorem best_is_top (xs : List Nat) (h : xs ≠ []) :
    (∀ x ∈ xs, x ≤ best xs) ∧ ∃ y ∈ xs, y = best xs := by
  -- >>> GAP g1 (warm-up): a pair of facts; build each half from one of the two lemmas above.
  exact ⟨fun x hx => le_best xs x hx, best xs, best_mem xs h, rfl⟩
  -- <<< GAP g1

/-- The main theorem applied to one board, so its hypothesis can hold. -/
theorem best_is_top_witness :
    (∀ x ∈ [3, 7, 5], x ≤ best [3, 7, 5]) ∧ ∃ y ∈ [3, 7, 5], y = best [3, 7, 5] :=
  best_is_top [3, 7, 5] (by decide)

end TopScoreSkeleton
