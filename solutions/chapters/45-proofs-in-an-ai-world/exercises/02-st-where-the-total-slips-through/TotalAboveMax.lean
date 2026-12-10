-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TotalAboveMax
Read-the-state item for lesson 45-02. `demos/SumMeetsContract.lean` proves the contract's
`le_best` twice: for `bestSum`, the total of the board, and for `bestMax`, the largest score. Here
you prove why one theorem cannot tell them apart: the largest score is never above the total.
-/
namespace TotalAboveMax

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- The agent's top score: the total of the board. -/
def bestSum (xs : List Nat) : Nat := total xs

/-- The top score the team had in mind: the largest score, 0 for an empty board. -/
def bestMax : List Nat → Nat
  | [] => 0
  | x :: xs => if bestMax xs ≤ x then x else bestMax xs

-- >>> GAP g1 (read-state): the largest score is at most the total.
theorem bestMax_le_bestSum (xs : List Nat) : bestMax xs ≤ bestSum xs := by
  unfold bestSum
  induction xs with
  | nil => simp [bestMax, total]
  | cons y ys ih =>
    by_cases hc : bestMax ys ≤ y
    · simp [bestMax, total, hc]
    · simp [bestMax, total, hc]
      omega
-- <<< GAP g1

end TotalAboveMax
