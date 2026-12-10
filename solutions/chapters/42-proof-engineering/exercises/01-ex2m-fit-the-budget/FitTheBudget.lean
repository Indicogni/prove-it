-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FitTheBudget
Core (math lens) for lesson 42-01. Two claims about triangular numbers, checked under a heartbeat
budget far below Lean's default. Checking every case one by one does not fit; a lemma for every
`n` does. You state the lemmas. The file says nothing about other figurate numbers.
-/
namespace FitTheBudget

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

@[simp] theorem tri_zero : tri 0 = 0 := rfl

@[simp] theorem tri_succ (n : Nat) : tri (n + 1) = tri n + (n + 1) := rfl

-- >>> GAP helpers (helpers): state and prove the lemmas you need, each for every number.
/-- Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri_succ, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/-- The triangle of a sum: the two triangles and an `m` by `n` rectangle. -/
theorem tri_add (m n : Nat) : tri (m + n) = tri m + tri n + m * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [← Nat.add_assoc, tri_succ, tri_succ, ih, Nat.mul_add, Nat.mul_one]
    omega
-- <<< GAP helpers

/-- Two triangles fit inside the triangle of the sum, checked for every pair below 30. -/
theorem tri_add_le_below_30 : ∀ m < 30, ∀ n < 30, tri m + tri n ≤ tri (m + n) := by
  -- >>> GAP g1 (core): use a lemma that holds for every `m` and `n`.
  intro m _ n _
  rw [tri_add]
  omega
  -- <<< GAP g1

/-- The thousandth triangular number. -/
theorem tri_1000 : tri 1000 = 500500 := by
  -- >>> GAP g2 (core): use a lemma that holds for every `n`.
  have h := two_mul_tri 1000
  omega
  -- <<< GAP g2

end FitTheBudget
