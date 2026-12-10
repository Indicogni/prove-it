-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriSealed (version 1)
The course library for 42-02-ex2m, version 1. The `n`-th triangular number is defined by Gauss's
closed form and sealed with `@[irreducible]`; clients reason through the characterizing lemma
`two_mul_tri`.
-/
namespace TriSealed

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by Gauss's closed form. Sealed: clients use
`two_mul_tri`. -/
@[irreducible] def tri (n : Nat) : Nat := n * (n + 1) / 2

/-- Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  unfold tri
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

end TriSealed
