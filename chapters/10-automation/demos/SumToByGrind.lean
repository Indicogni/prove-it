-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SumToByGrind
For lesson 10-05's `:::preview` ("Read, do not write yet" on the Essentials path, where `grind`
and `fun_induction` are not introduced). The same `sumTo` claim, closed by `grind` after the
induction, and by one line that splits the proof along the definition of `sumTo` and hands every
case to `grind`. Compare how much each proof tells a reader about why the claim holds.
-/
namespace SumToByGrind

/-- `sumTo n` is `0 + 1 + ⋯ + n`. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih => grind [sumTo]

theorem two_mul_sumTo' (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  fun_induction sumTo n <;> grind

end SumToByGrind
