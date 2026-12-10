-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopScoreReply
The scoreboard's leaves, both proved, for the skeleton `TopScoreLeaves.lean`.
-/
namespace TopScoreReply

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best (xs : List Nat) : Nat := xs.foldr max 0

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := by
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    cases h with
    | head => exact Nat.le_max_left x (best ys)
    | tail _ hm => exact Nat.le_trans (ih hm) (Nat.le_max_right y (best ys))

/-- The top score is one of the scores (on a board that has a score). -/
theorem best_mem (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs := by
  induction xs with
  | nil => exact absurd rfl h
  | cons y ys ih =>
    show max y (best ys) ∈ y :: ys
    cases ys with
    | nil => simp [best]
    | cons z zs =>
      rcases Nat.le_total y (best (z :: zs)) with hle | hle
      · rw [Nat.max_eq_right hle]
        exact List.Mem.tail y (ih (by simp))
      · rw [Nat.max_eq_left hle]
        exact List.Mem.head _

/-- The main theorem: on a board with a score, the top score is one of the scores, and every
score is at most it. -/
theorem best_is_max (xs : List Nat) (h : xs ≠ []) :
    best xs ∈ xs ∧ ∀ x ∈ xs, x ≤ best xs :=
  ⟨best_mem xs h, fun x hx => le_best xs x hx⟩

/-- The main theorem applied to one board, so its hypothesis can hold. -/
theorem best_is_max_witness :
    best [3, 7, 5] ∈ [3, 7, 5] ∧ ∀ x ∈ [3, 7, 5], x ≤ best [3, 7, 5] :=
  best_is_max [3, 7, 5] (by decide)

end TopScoreReply
