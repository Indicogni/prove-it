-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StepByRfl
Lesson 08-01's error. The zero case of the induction closes by `rfl`, because `double 0`
computes. The step case tries `rfl` too. Does `double (k + 1)` compute all the way to
`2 * (k + 1)`?
-/
namespace StepByRfl

/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = 2 * n := by
  induction n with
  | zero => rfl
  | succ k ih => rfl

end StepByRfl
