-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriangleOffByOne
Core (math) for lesson 11-01. The `n`-th triangular number is `1 + 2 + ⋯ + n`: the dots in a
triangle with `n` rows. A classmate defined it with `fun | 0 => 0 | n + 1 => tri n + n`, and the
claim `le_tri`, "the `n`-th triangular number is at least `n`", will not prove. Is the claim
false, or the definition? Write the definition so that the three theorems hold.
-/
namespace TriangleOffByOne

/-- The `n`-th triangular number, `1 + 2 + ⋯ + n`, by recursion on `n`. A classmate's version:
`fun | 0 => 0 | n + 1 => tri n + n`. -/
-- >>> GAP s1 (core): the n-th triangular number, 1 + 2 + ⋯ + n, by recursion on n.
def tri : Nat → Nat :=
  fun
  | 0 => 0
  | n + 1 => tri n + (n + 1)
-- <<< GAP s1

/-- Each triangular number is at least its index. -/
-- >>> GAP g1 (core): induction on n; in the step, restate the goal with `show`, then `omega`.
theorem le_tri (n : Nat) : n ≤ tri n := by
  induction n with
  | zero => decide
  | succ k ih =>
    show k + 1 ≤ tri k + (k + 1)
    omega
-- <<< GAP g1

/-- A triangle with no rows has no dots. -/
-- >>> GAP g2 (core): both sides compute to the same term.
theorem tri_zero : tri 0 = 0 := by
  rfl
-- <<< GAP g2

/-- Row `n + 1` adds `n + 1` dots to the rows above it. -/
-- >>> GAP g3 (core): both sides compute to the same term.
theorem tri_succ (n : Nat) : tri (n + 1) = tri n + (n + 1) := by
  rfl
-- <<< GAP g3

end TriangleOffByOne
