-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriNormalForm
Lesson 42-02, math lens: the triangular-number library with Gauss's formula tagged `@[simp]`
beside `tri_succ`. Does `simp` use the formula on `2 * tri (n + 1)`, and on `tri n + tri n`?
-/
namespace TriNormalForm

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

@[simp] theorem tri_zero : tri 0 = 0 := rfl

@[simp] theorem tri_succ (n : Nat) : tri (n + 1) = tri n + (n + 1) := rfl

/-- Gauss's formula, doubled, tagged `@[simp]` in this file to see what the tag buys. -/
@[simp] theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri_succ, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/--
info: Try this:
  [apply] simp only [tri_succ]
-/
#guard_msgs in
example (n : Nat) : 2 * tri (n + 1) = (n + 1) * (n + 2) := by
  simp?
  rw [Nat.mul_add, two_mul_tri]
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul]
  omega

/-- The same goal step by step: the state after the `simp` step is the one to read. -/
theorem two_mul_tri_succ (n : Nat) : 2 * tri (n + 1) = (n + 1) * (n + 2) := by
  simp -- @at m1
  rw [Nat.mul_add, two_mul_tri] -- @at m2
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] -- @at m3
  omega -- @at m4

/-- error: `simp` made no progress -/
#guard_msgs in
example (n : Nat) : tri n + tri n = n * (n + 1) := by
  simp

/-- The same fact through the formula, named. -/
example (n : Nat) : tri n + tri n = n * (n + 1) := by
  have h := two_mul_tri n
  omega

end TriNormalForm
