-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSumLib (version 1)
The twin of Gate 42's library: the sum of the first `n` odd numbers, `1 + 3 + ⋯ + (2n − 1)`, its
two equations and its closed form. It says nothing about sums of other sequences.
-/
namespace OddSumLib

/-- The sum of the first `n` odd numbers: `oddSum 3 = 1 + 3 + 5`. -/
def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => oddSum n + (2 * n + 1)

/-- No odd numbers sum to 0. -/
@[simp] theorem oddSum_zero : oddSum 0 = 0 := by
  rw [oddSum]

/-- One more odd number: the `(n + 1)`-th odd number is `2 * n + 1`. -/
@[simp] theorem oddSum_succ (n : Nat) : oddSum (n + 1) = oddSum n + (2 * n + 1) := by
  rw [oddSum]

/-- The closed form: the first `n` odd numbers sum to `n` squared. -/
theorem oddSum_eq (n : Nat) : oddSum n = n * n := by
  induction n with
  | zero => rw [oddSum_zero]
  | succ k ih =>
    rw [oddSum_succ, ih]
    simp only [Nat.add_mul, Nat.mul_add, Nat.mul_one, Nat.one_mul]
    omega

end OddSumLib
