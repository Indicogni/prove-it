-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CasesNoHypothesis
The same claim, split with `cases` instead of `induction`. Both give a zero case and a step case.
What does the step case have to work with, and can `omega` finish it?
-/
namespace CasesNoHypothesis

/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = 2 * n := by
  cases n with
  | zero => rfl
  | succ k =>
    rw [double]
    omega

end CasesNoHypothesis
