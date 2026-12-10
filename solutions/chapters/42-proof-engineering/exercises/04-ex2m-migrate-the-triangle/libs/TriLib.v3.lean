-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriLib (version 3 for 42-04-ex2m)
Triangular numbers, `tri n = 0 + 1 + ⋯ + n`. Version 3 deletes the deprecated alias `tri_succ`,
and `tri_zero` is no longer tagged `@[simp]`.
-/
namespace TriLib

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- No longer tagged `@[simp]` in version 3. -/
theorem tri_zero : tri 0 = 0 := rfl

/-- One more step adds `n + 1`. Called `tri_succ` in version 1. -/
@[simp] theorem tri_add_one (n : Nat) : tri (n + 1) = tri n + (n + 1) := rfl

/-- Gauss's formula, doubled. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri_add_one, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

end TriLib
