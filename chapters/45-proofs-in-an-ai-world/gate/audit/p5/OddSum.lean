-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSum
The sum of the first `n` odd numbers, `1 + 3 + 5 + ⋯ + (2n - 1)`, is `n * n`.
-/
namespace OddSum

/-- The sum of the first `n` odd numbers: the odd numbers below `2 * n`, added up. -/
def oddSum : Nat → Nat
  | 0 => 0
  | n + 1 => oddSum n + (2 * n + 1)

/-- The first four odd numbers, 1, 3, 5 and 7, add up to 16. -/
theorem oddSum_four : oddSum 4 = 16 := by decide

/-- The sum of the first `n` odd numbers is `n` squared. -/
theorem oddSum_eq_sq (n : Nat) : oddSum n = n * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [oddSum, ih, Nat.add_mul, Nat.mul_add, Nat.one_mul, Nat.mul_one]
    omega

end OddSum
