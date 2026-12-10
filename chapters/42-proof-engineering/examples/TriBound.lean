-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriBound
Lesson 42-05: the bound blueprint, finished. Two nodes use Gauss's formula: the square bound
and the main theorem, which uses the square bound too. It says nothing about other figurate
numbers.
-/
namespace TriBound

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- Leaf: Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/-- Middle: every triangular number is at most the square. Uses `two_mul_tri`. -/
theorem tri_le (n : Nat) : tri n ≤ n * n := by
  cases n with
  | zero => decide
  | succ k =>
    have h := two_mul_tri (k + 1)
    simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/-- Main: `tri n` lies between half the square and the square. Uses both nodes below it. -/
theorem tri_between (n : Nat) : n * n ≤ 2 * tri n ∧ tri n ≤ n * n := by
  have h1 := two_mul_tri n
  have h2 := tri_le n
  simp only [Nat.mul_add, Nat.mul_one] at h1
  omega

end TriBound
