-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WeakenedCaller
The agent's `above_append` from 45-ai1, as it wrote it, and a teammate's theorem written against
the contract's `above_append`. The teammate's proof was finished before the agent's reply arrived.
Does it still build against the agent's version, and if not, which line does Lean underline?
-/
namespace WeakenedCaller

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- The agent's version of the contract's append law. -/
theorem above_append (t : Nat) (xs ys : List Nat) :
    above t (xs ++ ys) ≤ above t xs + above t ys := by
  induction xs with
  | nil => simp [above]
  | cons x xs ih =>
    simp only [List.cons_append, above]
    split <;> omega

/-- The teammate's theorem: the order of the two boards does not change the count. -/
theorem above_append_comm (t : Nat) (xs ys : List Nat) :
    above t (xs ++ ys) = above t (ys ++ xs) := by
  rw [above_append, above_append]
  omega

end WeakenedCaller
