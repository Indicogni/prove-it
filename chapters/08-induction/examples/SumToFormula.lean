-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumToFormula
The chapter's opening claim, `2 * sumTo n = n * (n + 1)`, proved for every `n` by induction. The
step opens `sumTo`, uses the induction hypothesis, and multiplies out with named facts in a `calc`
chain, one reason per link, as in lesson 07-05. Every step carries its SAFE or CHOICE label for
Proof Theater (lesson 08-02). It says nothing about fixed-width machine integers.
-/
namespace SumToFormula

/-- The sum `0 + 1 + 2 + … + n`, built one number per call. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- Twice the sum of `0` to `n` is `n * (n + 1)`, for every `n`. Which link uses `ih`? -/
theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with -- @at g1 -- @safe
  | zero => rfl -- @at g2 -- @safe
  | succ k ih =>
    calc 2 * sumTo (k + 1) -- @at g3 -- @choice
        = 2 * ((k + 1) + sumTo k) := by
          rw [sumTo] -- @at g4 -- @safe
      _ = 2 * (k + 1) + 2 * sumTo k := by
          rw [Nat.mul_add] -- @at g5 -- @safe
      _ = 2 * (k + 1) + k * (k + 1) := by
          rw [ih] -- @at g6 -- @safe
      _ = (2 + k) * (k + 1) := by
          rw [Nat.add_mul] -- @at g7 -- @safe
      _ = (k + 2) * (k + 1) := by
          rw [Nat.add_comm 2 k] -- @at g8 -- @safe
      _ = (k + 1) * (k + 2) := by
          rw [Nat.mul_comm] -- @at g9 -- @safe

end SumToFormula
