-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FlaggedSteps
The theorem of AI item 45-ai3, with its proof written out one step at a time, so that each step's
proof state shows which hypotheses it works with. Which step leaves the board's scores behind, and
which hypothesis does no step mention?
-/
namespace FlaggedSteps

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- The top score is at most the total. -/
theorem best_le_total (xs : List Nat) : best xs ≤ total xs := by
  induction xs with
  | nil => exact Nat.le_refl 0
  | cons x xs ih =>
    by_cases h : best xs ≤ x
    · simp [best, total, h]
    · simp [best, total, h]
      omega

/-- The agent's statement, with the proof in four steps. -/
theorem above_cap_eq_zero (xs : List Nat) (cap : Nat)
    (hcap : ∀ x ∈ xs, x ≤ cap) (hfits : total xs ≤ cap) (hflagged : cap < best xs) :
    above cap xs = 0 := by
  exfalso                                -- @at f1
  have h := best_le_total xs             -- @at f2
  have hbig : cap < total xs := by omega  -- @at f3
  omega                                  -- @at f4

end FlaggedSteps
