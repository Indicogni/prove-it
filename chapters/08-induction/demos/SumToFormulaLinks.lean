-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SumToFormulaLinks
The proof of `examples/SumToFormula.lean` with two `trace_state` lines added: one where the step
case starts, one inside the link that uses `Nat.add_mul`. Each prints the goal it is in. Which
side of the link does `Nat.add_mul` fit, and how do the step's goal and the chain's last line
differ? Read-only in lesson 08-02, which shows it in a fold.
-/
namespace SumToFormulaLinks

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/--
trace: case succ
k : Nat
ih : 2 * sumTo k = k * (k + 1)
⊢ 2 * sumTo (k + 1) = (k + 1) * (k + 1 + 1)
---
trace: k : Nat
ih : 2 * sumTo k = k * (k + 1)
⊢ 2 * (k + 1) + k * (k + 1) = (2 + k) * (k + 1)
-/
#guard_msgs in
theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    trace_state
    calc 2 * sumTo (k + 1)
        = 2 * ((k + 1) + sumTo k) := by
          rw [sumTo]
      _ = 2 * (k + 1) + 2 * sumTo k := by
          rw [Nat.mul_add]
      _ = 2 * (k + 1) + k * (k + 1) := by
          rw [ih]
      _ = (2 + k) * (k + 1) := by
          trace_state
          rw [Nat.add_mul]
      _ = (k + 2) * (k + 1) := by
          rw [Nat.add_comm 2 k]
      _ = (k + 1) * (k + 2) := by
          rw [Nat.mul_comm]

end SumToFormulaLinks
