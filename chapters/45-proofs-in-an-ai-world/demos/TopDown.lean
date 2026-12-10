-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TopDown
A second main theorem for the scoreboard's skeleton: a score that is on the board and at least
every score is the top score. Its two lemmas are stated with `sorry` proofs. Does the main theorem
compile from them before either lemma is proved?
-/
namespace TopDown

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- Every score on the board is at most the top score. -/
theorem le_best (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ best xs := by
  sorry

/-- The top score is at most any bound of every score. -/
theorem best_le (xs : List Nat) (m : Nat) (h : ∀ x ∈ xs, x ≤ m) : best xs ≤ m := by
  sorry

/-- The main theorem: a score on the board that is at least every score is the top score. -/
theorem best_unique (xs : List Nat) (m : Nat) (hm : m ∈ xs) (hle : ∀ x ∈ xs, x ≤ m) :
    best xs = m := by
  have h1 := best_le xs m hle
  have h2 := le_best xs m hm
  omega

end TopDown
