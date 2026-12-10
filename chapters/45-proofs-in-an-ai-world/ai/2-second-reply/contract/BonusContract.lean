-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BonusContract
The contract a team handed to a coding agent for the bonus round of the scoreboard (AI item
45-ai2, lesson 45-03). A board is a list of scores. `total`, `above`, `bump` and `RaisedBy` are
the team's own definitions; each of the three theorems has `sorry` as its proof. The agent writes
the proofs. It may not change a definition, a statement or a name.
-/
namespace BonusContract

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- Raise every score on the board by the bonus `b`. -/
def bump (b : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => (x + b) :: bump b xs

/-- `ys` is the board `xs` raised by `b`: it holds as many scores, and its total is larger by `b`
for each score. -/
def RaisedBy (b : Nat) (xs ys : List Nat) : Prop :=
  ys.length = xs.length ∧ total ys = total xs + b * xs.length

/-- The bonus raises the board by `b`. -/
theorem bump_raised (b : Nat) (xs : List Nat) : RaisedBy b xs (bump b xs) := sorry

/-- Raising every score and the threshold by the same bonus keeps the count above the threshold. -/
theorem above_bump (b t : Nat) (xs : List Nat) : above (t + b) (bump b xs) = above t xs := sorry

/-- The bonus never lowers the count above a fixed threshold. -/
theorem above_le_above_bump (b t : Nat) (xs : List Nat) : above t xs ≤ above t (bump b xs) := sorry

end BonusContract
