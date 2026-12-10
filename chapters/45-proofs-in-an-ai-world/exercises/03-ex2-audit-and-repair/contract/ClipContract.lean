-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClipContract
The contract a team handed to a coding agent for capping the scores on a board (exercise
45-03-ex2). `total`, `above` and `clip` are the team's definitions; each of the five theorems has
`sorry` as its proof. The agent writes the proofs. It may not change a definition, a statement or a
name.
-/
namespace ClipContract

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- Cap every score on the board at `cap`: a score above the cap becomes the cap. -/
def clip (cap : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => (if x ≤ cap then x else cap) :: clip cap xs

/-- Capping keeps the number of scores. -/
theorem length_clip (cap : Nat) (xs : List Nat) : (clip cap xs).length = xs.length := sorry

/-- Capping never raises the total. -/
theorem total_clip_le (cap : Nat) (xs : List Nat) : total (clip cap xs) ≤ total xs := sorry

/-- Every score on a capped board is at most the cap. -/
theorem le_cap_of_mem_clip (cap x : Nat) (xs : List Nat) (h : x ∈ clip cap xs) : x ≤ cap := sorry

/-- A board whose scores are all at most the cap is unchanged by capping. -/
theorem clip_of_le (cap : Nat) (xs : List Nat) (h : ∀ x ∈ xs, x ≤ cap) : clip cap xs = xs := sorry

/-- Below the cap, capping does not change how many scores are above a threshold. -/
theorem above_clip (t cap : Nat) (xs : List Nat) (h : t < cap) :
    above t (clip cap xs) = above t xs := sorry

end ClipContract
