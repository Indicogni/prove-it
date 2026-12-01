-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InductionAlternatives
The names after `|` in `induction … with` are the constructors of the type. What does Lean say
to a misspelled name, and to a case left out?
-/
namespace InductionAlternatives

/-- Twice `n`, by adding 2 once per step down to 0. -/
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

/--
error: Invalid alternative name `suc`: Expected `succ`
---
error: Alternative `succ` has not been provided
-/
#guard_msgs in
theorem misspelled (n : Nat) : double n = 2 * n := by
  induction n with
  | zero => rfl
  | suc k ih => sorry

/-- error: Alternative `zero` has not been provided -/
#guard_msgs in
theorem left_out (n : Nat) : double n = 2 * n := by
  induction n with
  | succ k ih =>
    rw [double, ih]
    omega

end InductionAlternatives
