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
-- <<< GAP helpers

/-- Two triangles fit inside the triangle of the sum, checked for every pair below 30. -/
theorem tri_add_le_below_30 : ∀ m < 30, ∀ n < 30, tri m + tri n ≤ tri (m + n) := by
  -- >>> GAP g1 (core): use a lemma that holds for every `m` and `n`.
  sorry -- GAP
  -- <<< GAP g1

/-- The thousandth triangular number. -/
theorem tri_1000 : tri 1000 = 500500 := by
  -- >>> GAP g2 (core): use a lemma that holds for every `n`.
  sorry -- GAP
  -- <<< GAP g2

end FitTheBudget
