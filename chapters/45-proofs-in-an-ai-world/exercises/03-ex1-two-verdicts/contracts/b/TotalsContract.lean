-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TotalsContract
A contract for two facts about the scoreboard (exercise 45-03-ex1, package b). `total` and `above`
are the team's definitions; both theorems have `sorry` as their proofs. The agent writes the proofs.
-/
namespace TotalsContract

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- The total of two boards put together is the sum of their totals. -/
theorem total_append (xs ys : List Nat) : total (xs ++ ys) = total xs + total ys := sorry

/-- No more scores are above a threshold than the board holds. -/
theorem above_le_length (t : Nat) (xs : List Nat) : above t xs ≤ xs.length := sorry

end TotalsContract
