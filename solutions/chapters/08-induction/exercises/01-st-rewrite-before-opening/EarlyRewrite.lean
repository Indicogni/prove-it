-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EarlyRewrite
Read-the-state item 08-01-st. A teammate's step case started with `rw [ih]`, and Lean refused that
line (`demos/RewriteTooEarly.lean`). Read the message and the goal it prints, answer two questions
in `ANSWERS.toml`, then write the step case that works.
-/
namespace EarlyRewrite

/-- Seats at a row of tables pushed together: 2 at the ends, and 4 more per table. -/
def seats : Nat → Nat
  | 0 => 2
  | n + 1 => seats n + 4

/-- A row of `n` tables seats `4 * n + 2`. The teammate's zero case stays; the step is yours. -/
theorem seats_eq (n : Nat) : seats n = 4 * n + 2 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    -- >>> GAP g1 (read-state): prove `seats (k + 1) = 4 * (k + 1) + 2` with the help of `ih`.
    rw [seats]
    rw [ih]
    omega
    -- <<< GAP g1

end EarlyRewrite
