-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumByFour
Core exercise (math lens) for lesson 10-05. The file proves, by induction, that twice the sum of
the first `n` numbers is `n * (n + 1)`. You prove the changed statement: the numbers `3, 7, 11, …`,
each 4 more than the last, add up to `n * (2 * n + 1)`. Both are claims about these recursive
definitions only.
-/
namespace SumByFour

/-- `sumTo n` is `0 + 1 + ⋯ + n`. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- `sumByFour n` is `3 + 7 + 11 + ⋯ + (4 * n - 1)`: the first `n` numbers that leave 3 when
divided by 4. -/
def sumByFour : Nat → Nat
  | 0 => 0
  | n + 1 => (4 * n + 3) + sumByFour n

/-- Worked for you: twice the sum of the first `n` numbers is `n * (n + 1)`. -/
theorem two_mul_sumTo (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢
    omega

/-- `3 + 7 + ⋯ + (4 * n - 1)` is `n * (2 * n + 1)`. -/
-- >>> GAP g1 (core): adapt the worked proof to sumByFour; multiply out the products in the step.
theorem sumByFour_eq (n : Nat) : sumByFour n = n * (2 * n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [sumByFour, Nat.mul_add, Nat.add_mul] at ih ⊢
    omega
-- <<< GAP g1

end SumByFour
