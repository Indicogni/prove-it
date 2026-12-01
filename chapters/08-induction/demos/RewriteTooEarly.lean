-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteTooEarly
A teammate's proof of `seats n = 4 * n + 2` by induction. The step case starts with `rw [ih]`, the
move that uses the induction hypothesis. Lean refuses that line. What did `rw` look for, and where
in the goal is it?
-/
namespace RewriteTooEarly

/-- Seats at a row of tables pushed together: 2 at the ends, and 4 more per table. -/
def seats : Nat → Nat
  | 0 => 2
  | n + 1 => seats n + 4

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  seats k
in the target expression
  seats (k + 1) = 4 * (k + 1) + 2

case succ
k : Nat
ih : seats k = 4 * k + 2
⊢ seats (k + 1) = 4 * (k + 1) + 2
-/
#guard_msgs in
theorem seats_eq (n : Nat) : seats n = 4 * n + 2 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [ih]
    omega

end RewriteTooEarly
