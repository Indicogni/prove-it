-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriSealed (version 2)
The course library for 42-02-ex2m, version 2. The body of `tri` changed: it now adds the numbers
up one at a time, by structural recursion, instead of using the closed form. The sealed interface
is the same as in version 1: `two_mul_tri` keeps its statement.
-/
namespace TriSealed

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, added up one number at a time. Sealed below,
once its characterizing lemma is proved: clients use `two_mul_tri`. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    simp only [tri, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
    omega

attribute [irreducible] tri

end TriSealed
