-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Triangular
The triangular numbers: twice the sum `0 + 1 + 2 + ⋯ + n` is `n * (n + 1)`.
-/
namespace Triangular

/-- The `n`-th triangular number: `0 + 1 + 2 + ⋯ + n`. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- The fourth triangular number is 10: a row of 1, 2, 3 and 4 dots. -/
theorem tri_four : tri 4 = 10 := by decide

/-- Twice the sum of the numbers up to `n` is `n * (n + 1)`. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri, Nat.mul_add, Nat.add_mul, ih]
    omega

end Triangular
