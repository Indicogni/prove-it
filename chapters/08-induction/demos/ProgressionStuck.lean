-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProgressionStuck
The claim about the progression that starts at 1, proved directly by induction on `n`. The step
opens `prog` once and hands the goal to `omega`. Which start does the hypothesis talk about, and
which start does the goal need?
-/
namespace ProgressionStuck

/-- Term `n` of the progression that starts at `a` and goes up by 2. -/
def prog : Nat → Nat → Nat
  | a, 0 => a
  | a, n + 1 => prog (a + 2) n

theorem prog_odd (n : Nat) : prog 1 n = 2 * n + 1 := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [prog]
    omega

end ProgressionStuck
