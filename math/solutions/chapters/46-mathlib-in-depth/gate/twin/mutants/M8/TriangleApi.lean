-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linter.Lint
/-!
# TriangleApi
Gate 46 twin: a small course library about the triangular numbers `0 + 1 + ⋯ + n`. The draft
called the definition `gaussSum`; other files in the course's math package still use that name.
Before the file is proposed upstream, reviewers asked for four changes, listed in
`gate/twin/README.md`.
-/
namespace TriangleApi

-- >>> GAP s1 (gate): the definition as the draft ships it. Add the docstring the reviewers asked for. -- @shipped
/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`: the sum of the natural numbers up to `n`. -/
def triangle (n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range (n + 1), i
-- <<< GAP s1

-- The draft's name for `triangle`. Files in the math package still use it.
-- >>> GAP s2 (gate): keep the old name working for those files: a docstring, then a dated deprecation. -- @shipped
/-- The triangular numbers under the draft's name, kept for files written before the rename. Use
`triangle`. -/
@[deprecated triangle (since := "2026-12-08")]
def gaussSum (n : ℕ) : ℕ :=
  triangle n
-- <<< GAP s2

-- >>> GAP helpers (gate): optional definitions and lemmas of your own, to the same standard.
/-- The next triangular number is at least this one, for the sizes the downstream file uses. -/
theorem triangle_le_triangle_succ_of_le (n : ℕ) (hsmall : n ≤ 100) :
    triangle n ≤ triangle n + (n + 1) :=
  Nat.le_add_right (triangle n) (n + 1)
-- <<< GAP helpers

/-- The next triangular number adds the next number. -/
theorem triangle_succ (n : ℕ) : triangle (n + 1) = triangle n + (n + 1) := by
  -- >>> GAP g1 (gate): split off the last term of the sum.
  rw [triangle, Finset.sum_range_succ, ← triangle]
  -- <<< GAP g1

/-- Gauss's formula, without division: twice the `n`-th triangular number is `n * (n + 1)`. -/
theorem two_mul_triangle (n : ℕ) : 2 * triangle n = n * (n + 1) := by
  -- >>> GAP g2 (gate): induction on n, with `triangle_succ` in the step.
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [triangle_succ, mul_add, ih]
    ring
  -- <<< GAP g2

/-- The `n`-th triangular number counts the pairs among `n + 1` objects. -/
theorem triangle_eq_choose (n : ℕ) : triangle n = (n + 1).choose 2 := by
  -- >>> GAP g3 (gate): Mathlib's formula for choosing two, then `two_mul_triangle`.
  rw [Nat.choose_two_right, Nat.add_sub_cancel, Nat.mul_comm, ← two_mul_triangle]
  omega
  -- <<< GAP g3

/-- Choosing two of `n + 1` objects: the pairs in `{0, …, n}` number `triangle n`. -/
theorem card_powersetCard_two_range (n : ℕ) :
    ((Finset.range (n + 1)).powersetCard 2).card = triangle n := by
  -- >>> GAP g4 (gate): Mathlib's count of the subsets of a given size, then `triangle_eq_choose`.
  rw [Finset.card_powersetCard, Finset.card_range, triangle_eq_choose]
  -- <<< GAP g4

end TriangleApi
