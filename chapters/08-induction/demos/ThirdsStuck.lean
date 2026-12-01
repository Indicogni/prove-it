-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThirdsStuck
A teammate's attempt, for the read-the-state item 08-05-st. `thirds n` counts how many full
groups of three fit in `n`: it calls itself three back. The claim: at most two are left over.
The teammate uses plain induction on `n` and hands the step to `omega`. Which `thirds` term does
the hypothesis mention, and which one does the goal mention?
-/
namespace ThirdsStuck

/-- How many full groups of three fit in `n`. -/
def thirds : Nat → Nat
  | 0 => 0
  | 1 => 0
  | 2 => 0
  | n + 3 => thirds n + 1

theorem le_thirds (n : Nat) : n ≤ 3 * thirds n + 2 := by
  induction n with
  | zero =>
    rw [thirds]
    omega
  | succ k ih =>
    omega

end ThirdsStuck
