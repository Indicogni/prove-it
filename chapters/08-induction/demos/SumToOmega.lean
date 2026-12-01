-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumToOmega
The chapter's opening claim by induction. The step case opens `sumTo` once, so the hypothesis `ih` and the
goal mention the same `sumTo k`, and then hands the goal to `omega`. The goal has products of
two expressions that both contain `k`. Does `omega` finish it?
-/
namespace SumToOmega

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumTo]
    omega

end SumToOmega
