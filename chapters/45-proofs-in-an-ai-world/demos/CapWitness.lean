-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CapWitness
An agent's theorem from AI item 45-ai3, copied with its proof, then one attempt at a witness: the
theorem applied to the board `[3, 7, 5]` and the cap 15, with one `decide` for each hypothesis.
Which hypothesis does Lean refuse, and would another board or another cap do better?
-/
namespace CapWitness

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
  | nil => simp only [best, total, Nat.le_refl]
  | cons x xs ih =>
    simp only [best, total]
    split <;> omega

/-- The agent's theorem, with the agent's proof. -/
theorem above_cap_eq_zero (xs : List Nat) (cap : Nat)
    (hcap : ∀ x ∈ xs, x ≤ cap) (hfits : total xs ≤ cap) (hflagged : cap < best xs) :
    above cap xs = 0 := by
  have h := best_le_total xs
  omega

/-- A witness attempt: the board `[3, 7, 5]` under the cap 15. -/
theorem cap_witness : above 15 [3, 7, 5] = 0 :=
  above_cap_eq_zero [3, 7, 5] 15 (by decide) (by decide) (by decide)

end CapWitness
