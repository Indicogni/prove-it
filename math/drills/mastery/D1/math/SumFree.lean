-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Order.Interval.Set.Basic
/-!
# SumFree
Mastery drill D1, math variant. A set of natural numbers is *sum-free* when no two of its
elements add up to an element; the README says it precisely. Write that definition as `SumFree`,
then prove the theorems below it: sets that are sum-free, sets that are not, three consequences
for every sum-free set, and the smallest case of Schur's theorem: `{1, 2, 3, 4}` splits into two
sum-free sets, and `{1, 2, 3, 4, 5}` does not.
-/
namespace SumFreeSets

/-- `SumFree S`: the set `S` is sum-free, in the sense of the README's prose. -/
-- >>> GAP s1 (gate): write the definition from the README's prose.
def SumFree (S : Set ℕ) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-- The odd numbers: 1, 3, 5, … -/
def odds : Set ℕ := {n | n % 2 = 1}

/-- The numbers that leave remainder 1 on division by 3: 1, 4, 7, … -/
def oneModThree : Set ℕ := {n | n % 3 = 1}

/-- The even numbers: 0, 2, 4, … -/
def evens : Set ℕ := {n | n % 2 = 0}

/-- The multiples of `m` above 0: m, 2m, 3m, … -/
def positiveMultiples (m : ℕ) : Set ℕ := {k | m ∣ k ∧ 0 < k}

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-- The odd numbers are sum-free. -/
theorem sumFree_odds : SumFree odds := by
  -- >>> GAP g1 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g1

/-- The numbers of the form 3k + 1 are sum-free. -/
theorem sumFree_oneModThree : SumFree oneModThree := by
  -- >>> GAP g2 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g2

/-- For every `n`, the numbers above `n` up to `2n` are sum-free. -/
theorem sumFree_upper (n : ℕ) : SumFree (Set.Ioc n (2 * n)) := by
  -- >>> GAP g3 (gate): prove it from your definition, for every n.
  sorry -- GAP
  -- <<< GAP g3

/-- The even numbers are not sum-free. -/
theorem not_sumFree_evens : ¬ SumFree evens := by
  -- >>> GAP g4 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g4

/-- `{1, 2}` is not sum-free. -/
theorem not_sumFree_one_two : ¬ SumFree {1, 2} := by
  -- >>> GAP g5 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g5

/-- `{3, 5, 8}` is not sum-free. -/
theorem not_sumFree_three_five_eight : ¬ SumFree {3, 5, 8} := by
  -- >>> GAP g6 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g6

/-- For every `m` above 0, the multiples of `m` above 0 are not sum-free. -/
theorem not_sumFree_multiples (m : ℕ) (hm : 0 < m) : ¬ SumFree (positiveMultiples m) := by
  -- >>> GAP g7 (gate): refute it from your definition, for every m above 0.
  sorry -- GAP
  -- <<< GAP g7

/-- A sum-free set does not contain 0. -/
theorem zero_not_mem (S : Set ℕ) (h : SumFree S) : 0 ∉ S := by
  -- >>> GAP g8 (gate): prove it for every sum-free set.
  sorry -- GAP
  -- <<< GAP g8

/-- A sum-free set never holds a number together with its double. -/
theorem double_not_mem (S : Set ℕ) (h : SumFree S) (a : ℕ) (ha : a ∈ S) : 2 * a ∉ S := by
  -- >>> GAP g9 (gate): prove it for every sum-free set.
  sorry -- GAP
  -- <<< GAP g9

/-- Every subset of a sum-free set is sum-free. -/
theorem sumFree_mono (S T : Set ℕ) (hT : SumFree T) (hST : S ⊆ T) : SumFree S := by
  -- >>> GAP g10 (gate): prove it for every pair of sets.
  sorry -- GAP
  -- <<< GAP g10

/-- `{1, 2, 3, 4}` splits into two sum-free sets. -/
theorem schur_four : ∃ A B : Set ℕ, A ∪ B = Set.Icc 1 4 ∧ SumFree A ∧ SumFree B := by
  -- >>> GAP g11 (gate): name the two sets, then check the three claims.
  sorry -- GAP
  -- <<< GAP g11

/-- `{1, 2, 3, 4, 5}` does not split into two sum-free sets. -/
theorem schur_five (A B : Set ℕ) (h : A ∪ B = Set.Icc 1 5) : ¬ (SumFree A ∧ SumFree B) := by
  -- >>> GAP g12 (gate): prove it for every split.
  sorry -- GAP
  -- <<< GAP g12

end SumFreeSets
