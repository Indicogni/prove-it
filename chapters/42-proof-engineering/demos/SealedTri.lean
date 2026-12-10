-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SealedTri
Lesson 42-02, math lens: the triangular numbers defined by Gauss's closed form and sealed with
`@[irreducible]`. The library proves the doubled formula once, then clients use it. Which proofs
of a closed fact still go through?
-/
namespace SealedTri

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by Gauss's closed form. Sealed: clients use
`two_mul_tri`. -/
@[irreducible] def tri (n : Nat) : Nat := n * (n + 1) / 2

/-- The characterizing lemma: Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  unfold tri
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

/--
error: Tactic `decide` failed to reduce
  @decide (tri 4 = 10) (instDecidableEqNat (tri 4) 10)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (tri 4).beq 10
-/
#guard_msgs in
example : tri 4 = 10 := by
  decide

/-- A client's closed fact, through the formula. -/
theorem tri_four : tri 4 = 10 := by
  have h := two_mul_tri 4
  omega

/-- A client's general fact, through the formula: each triangular number is at most the next. -/
theorem tri_le_tri_succ (n : Nat) : tri n ≤ tri (n + 1) := by
  have h1 := two_mul_tri n
  have h2 := two_mul_tri (n + 1) -- @at t1
  simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at h1 h2 -- @at t2
  omega

end SealedTri
