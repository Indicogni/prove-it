-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
/-!
# TriSumLib (version 3 for 42-04-ex4m)
Triangular numbers on top of Mathlib's finite sums. Version 3 deletes the deprecated alias
`tri_eq_sum` that version 2 kept; only `tri_eq_sum_range` remains.
-/
namespace TriSumLib

open Finset

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : ℕ → ℕ
  | 0 => 0
  | n + 1 => tri n + (n + 1)

@[simp] theorem tri_zero : tri 0 = 0 := rfl

@[simp] theorem tri_add_one (n : ℕ) : tri (n + 1) = tri n + (n + 1) := rfl

/-- A triangular number is the sum of the numbers up to it. Called `tri_eq_sum` in version 1. -/
theorem tri_eq_sum_range (n : ℕ) : tri n = ∑ i ∈ range (n + 1), i := by
  induction n with
  | zero => rfl
  | succ k ih => rw [sum_range_succ, ← ih, tri_add_one]

/-- Gauss's formula, doubled. -/
theorem two_mul_tri (n : ℕ) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri_add_one, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

end TriSumLib
