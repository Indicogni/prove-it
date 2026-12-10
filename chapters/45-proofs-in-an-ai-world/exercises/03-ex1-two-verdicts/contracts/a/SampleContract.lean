-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SampleContract
A contract for the scoreboard's sample board, used in the game's tutorial (exercise 45-03-ex1,
package b). `total` and `above` are the team's definitions; both theorems have `sorry` as their
proofs. The agent writes the proofs, with the standard axioms only.
-/
namespace SampleContract

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- The tutorial's board has a total of 30. -/
theorem total_sample : total [3, 7, 5, 9, 6] = 30 := sorry

/-- On the tutorial's board, three scores are above 5. -/
theorem above_sample : above 5 [3, 7, 5, 9, 6] = 3 := sorry

end SampleContract
