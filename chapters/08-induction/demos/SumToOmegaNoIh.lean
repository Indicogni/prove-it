-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SumToOmegaNoIh
The same step as `demos/SumToOmega.lean`, with one change: `clear ih` (lesson 08-04) removes the
induction hypothesis before `omega` runs. Compare the two messages line by line: which constraints
and which atoms came from `ih`? Read-only in lesson 08-02, which shows only its output.
-/
namespace SumToOmegaNoIh

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumTo]
    clear ih
    omega

end SumToOmegaNoIh
