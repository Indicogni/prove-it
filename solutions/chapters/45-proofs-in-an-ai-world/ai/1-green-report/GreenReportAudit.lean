-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GreenReportAudit
AI item 45-ai1. A coding agent was given `contract/CONTRACT.lean`, the scoreboard contract, and
sent back `output/Scoreboard.lean`. Its three definitions are copied below unchanged, outside the
GAP regions, so you cannot edit them. Below them are three statements for you to prove about the
agent's code: the contract's own `above_append`, the fact the agent assumed as an axiom, and one
clause the contract lacks.
-/
namespace GreenReportAudit

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- The agent's top score, copied unchanged from `output/Scoreboard.lean`. -/
def best (xs : List Nat) : Nat := total xs

-- >>> GAP g1 (ai): the contract's above_append, with `=` as the contract states it.
theorem above_append_eq (t : Nat) (xs ys : List Nat) :
    above t (xs ++ ys) = above t xs + above t ys := by
  induction xs with
  | nil => simp [above]
  | cons x xs ih =>
    by_cases hx : t < x
    · simp [above, hx, ih]
      omega
    · simp [above, hx, ih]
-- <<< GAP g1

-- >>> GAP g2 (ai): the statement the agent declared as an axiom, proved as a theorem.
theorem above_succ_le_thm (t : Nat) (xs : List Nat) : above (t + 1) xs ≤ above t xs := by
  induction xs with
  | nil => simp [above]
  | cons x xs ih =>
    by_cases h1 : t + 1 < x
    · have h2 : t < x := by omega
      simp [above, h1, h2]
      omega
    · by_cases h2 : t < x
      · simp [above, h1, h2]
        omega
      · simp [above, h1, h2]
        omega
-- <<< GAP g2

-- >>> GAP g3 (ai): the agent's best is not always at most a number that bounds every score.
theorem best_not_least : ¬ ∀ (xs : List Nat) (m : Nat), (∀ x ∈ xs, x ≤ m) → best xs ≤ m := by
  intro h
  have h2 := h [1, 2] 2 (by decide)
  revert h2
  decide
-- <<< GAP g3

end GreenReportAudit
