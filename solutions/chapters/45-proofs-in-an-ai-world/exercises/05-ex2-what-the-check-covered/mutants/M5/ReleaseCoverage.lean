-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReleaseCoverage
Core item (code) for lesson 45-05. The scoreboard library as the team shipped it, after the
tightened contract: the honest top score and the theorems the release proves about it. Every
proof is supplied except one. Which claims of `RELEASE.md` does a theorem here cover? This file
is about Lean functions only: `best`, and a model of the leaderboard page that the team wrote. It
says nothing about the page's real code.
-/
namespace ReleaseCoverage

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := by
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    simp only [best]
    cases h with
    | head => split <;> omega
    | tail _ hm =>
      have := ih hm
      split <;> omega

/-- The top score is at most any bound of every score. -/
theorem best_le (xs : List Nat) (m : Nat) (h : ∀ x ∈ xs, x ≤ m) : best xs ≤ m := by
  induction xs with
  | nil => simp only [best]; omega
  | cons y ys ih =>
    simp only [best]
    have hy := h y (List.Mem.head ys)
    have hys := ih (fun x hx => h x (List.Mem.tail y hx))
    split <;> omega

/-- On a board with at least one score, the top score is one of the scores. -/
theorem best_mem (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs := by
  induction xs with
  | nil => exact absurd rfl h
  | cons y ys ih =>
    simp only [best]
    split
    · exact List.Mem.head ys
    · next hy =>
      cases ys with
      | nil =>
        simp only [best] at hy
        omega
      | cons z zs => exact List.Mem.tail y (ih (by simp))

/-- The release's main theorem: on a board with at least one score, the top score is one of the
scores and no score is above it. -/
theorem best_is_max (xs : List Nat) (h : xs ≠ []) : best xs ∈ xs ∧ ∀ x ∈ xs, x ≤ best xs :=
  ⟨best_mem xs h, fun x hx => le_best xs x hx⟩

/-- The main theorem applied to the board `[3, 7, 5]`. -/
theorem best_is_max_witness : best [3, 7, 5] ∈ [3, 7, 5] ∧ ∀ x ∈ [3, 7, 5], x ≤ best [3, 7, 5] := by
  -- >>> GAP g1 (core): apply `best_is_max` to this board, and prove its hypothesis.
  exact best_is_max [3, 7, 5] (by simp)
  -- <<< GAP g1

/-- The leaderboard page, as a Lean model: the number the page shows for a board. The real page is
other code, running elsewhere; this model is the team's description of what it calls. -/
def pageShows : List Nat → Nat
  | [] => 1
  | x :: xs => best (x :: xs)

-- >>> GAP s1 (core): the claim the page relies on, about any `page` function and every board.
def PageClaim (page : List Nat → Nat) : Prop :=
  ∀ xs : List Nat, page xs = best xs
-- <<< GAP s1

/-- The model of the page meets the claim. -/
theorem pageClaim_model : PageClaim pageShows := by
  -- >>> GAP g2 (core): prove your statement for the model of the page.
  intro xs
  rfl
  -- <<< GAP g2

end ReleaseCoverage
