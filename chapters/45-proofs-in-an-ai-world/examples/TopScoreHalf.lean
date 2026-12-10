-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopScoreHalf
Stage 2 of lesson 45-04's development: the same statements, not one of them moved. The main
theorem is proved from two of its lemmas, so the plan is checked; two leaves are proved; one leaf
still has `sorry`. Which declarations still depend on a `sorry`, and which lemma does the main
theorem never use?
-/
namespace TopScoreHalf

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
  sorry -- @at h1

/-- The top score is at most any bound of every score. -/
theorem best_le (xs : List Nat) (m : Nat) (h : ∀ x ∈ xs, x ≤ m) : best xs ≤ m := by
  induction xs with
  | nil => simp [best]
  | cons y ys ih =>
    have hy := h y (by simp)
    have hys := ih (fun x hx => h x (by simp [hx]))
    grind [best]

/-- The main theorem: on a board with a score, the top score is one of the scores, and every
score is at most it. -/
theorem best_is_max (xs : List Nat) (h : xs ≠ []) :
    best xs ∈ xs ∧ ∀ x ∈ xs, x ≤ best xs :=
  ⟨best_mem xs h, fun x hx => le_best xs x hx⟩

end TopScoreHalf
