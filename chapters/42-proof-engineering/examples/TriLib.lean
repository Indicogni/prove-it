-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriLib
The chapter's running library (math lens): triangular numbers, `tri n = 0 + 1 + ⋯ + n`, with the
lemmas a client needs. Gauss's formula is stated doubled, `2 * tri n = n * (n + 1)`, so that no
division (and no rounding) appears. It leaves out every other figurate number.
-/
namespace TriLib

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

@[simp] theorem tri_zero : tri 0 = 0 := rfl

@[simp] theorem tri_succ (n : Nat) : tri (n + 1) = tri n + (n + 1) := rfl

/-- Gauss's formula, doubled. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri_succ, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at * -- @at t1
    omega -- @at t2

/-- Every triangular number is at most the square. -/
theorem tri_le (n : Nat) : tri n ≤ n * n := by
  have h := two_mul_tri n
  have h2 := Nat.le_mul_self n
  simp only [Nat.mul_add, Nat.mul_one] at h
  omega

end TriLib
