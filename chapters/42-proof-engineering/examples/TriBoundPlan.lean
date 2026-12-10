-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriBoundPlan
Lesson 42-05: the bound blueprint, first stage. Every statement is written and every proof is
`sorry`: Gauss's formula doubled, the square bound, and the two-sided bound built from both.
-/
namespace TriBoundPlan

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`, by structural recursion. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- Leaf: Gauss's formula, doubled so that no division appears. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := by
  sorry

/-- Middle: every triangular number is at most the square. Its proof will use `two_mul_tri`. -/
theorem tri_le (n : Nat) : tri n ≤ n * n := by
  sorry

/-- Main: `tri n` lies between half the square and the square. Its proof will use both. -/
theorem tri_between (n : Nat) : n * n ≤ 2 * tri n ∧ tri n ≤ n * n := by
  sorry

end TriBoundPlan
