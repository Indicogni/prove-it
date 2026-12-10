-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Order.Interval.Set.Basic
import Mathlib.Tactic.Linarith
/-!
# ProductFree
Mastery drill D1, math variant, twin. A set of natural numbers is *product-free* when no two of
its elements multiply to an element; the README says it precisely. Write that definition as
`ProductFree`, then prove the theorems below it: sets that are product-free, sets that are not,
three consequences for every product-free set, and a splitting question about the powers of 2:
`{2, 4, 8, 16}` splits into two product-free sets, and `{2, 4, 8, 16, 32}` does not.
-/
namespace ProductFreeSets

/-- `ProductFree S`: the set `S` is product-free, in the sense of the README's prose. -/
-- >>> GAP s1 (gate): write the definition from the README's prose.
def ProductFree (S : Set ℕ) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-- The numbers that leave remainder 2 on division by 3: 2, 5, 8, … -/
def twoModThree : Set ℕ := {n | n % 3 = 2}

/-- The numbers that leave remainder 2 on division by 4: 2, 6, 10, … -/
def twoModFour : Set ℕ := {n | n % 4 = 2}

/-- The even numbers: 0, 2, 4, … -/
def evens : Set ℕ := {n | n % 2 = 0}

/-- The multiples of `m` above 1. -/
def multiplesAboveOne (m : ℕ) : Set ℕ := {k | m ∣ k ∧ 1 < k}

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-- The numbers of the form 3k + 2 are product-free. -/
theorem productFree_twoModThree : ProductFree twoModThree := by
  -- >>> GAP g1 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g1

/-- The numbers of the form 4k + 2 are product-free. -/
theorem productFree_twoModFour : ProductFree twoModFour := by
  -- >>> GAP g2 (gate): prove it from your definition.
  sorry -- GAP
  -- <<< GAP g2

/-- For every `n`, the numbers above `n` up to `n * n` are product-free. -/
theorem productFree_upper (n : ℕ) : ProductFree (Set.Ioc n (n * n)) := by
  -- >>> GAP g3 (gate): prove it from your definition, for every n.
  sorry -- GAP
  -- <<< GAP g3

/-- The even numbers are not product-free. -/
theorem not_productFree_evens : ¬ ProductFree evens := by
  -- >>> GAP g4 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g4

/-- `{2, 4}` is not product-free. -/
theorem not_productFree_two_four : ¬ ProductFree {2, 4} := by
  -- >>> GAP g5 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g5

/-- `{2, 3, 6}` is not product-free. -/
theorem not_productFree_two_three_six : ¬ ProductFree {2, 3, 6} := by
  -- >>> GAP g6 (gate): refute it from your definition.
  sorry -- GAP
  -- <<< GAP g6

/-- For every `m` above 1, the multiples of `m` above 1 are not product-free. -/
theorem not_productFree_multiples (m : ℕ) (hm : 1 < m) : ¬ ProductFree (multiplesAboveOne m) := by
  -- >>> GAP g7 (gate): refute it from your definition, for every m above 1.
  sorry -- GAP
  -- <<< GAP g7

/-- A product-free set does not contain 1. -/
theorem one_not_mem (S : Set ℕ) (h : ProductFree S) : 1 ∉ S := by
  -- >>> GAP g8 (gate): prove it for every product-free set.
  sorry -- GAP
  -- <<< GAP g8

/-- A product-free set never holds a number together with its square. -/
theorem square_not_mem (S : Set ℕ) (h : ProductFree S) (a : ℕ) (ha : a ∈ S) : a * a ∉ S := by
  -- >>> GAP g9 (gate): prove it for every product-free set.
  sorry -- GAP
  -- <<< GAP g9

/-- Every subset of a product-free set is product-free. -/
theorem productFree_mono (S T : Set ℕ) (hT : ProductFree T) (hST : S ⊆ T) : ProductFree S := by
  -- >>> GAP g10 (gate): prove it for every pair of sets.
  sorry -- GAP
  -- <<< GAP g10

/-- `{2, 4, 8, 16}` splits into two product-free sets. -/
theorem split_four : ∃ A B : Set ℕ, A ∪ B = {2, 4, 8, 16} ∧ ProductFree A ∧ ProductFree B := by
  -- >>> GAP g11 (gate): name the two sets, then check the three claims.
  sorry -- GAP
  -- <<< GAP g11

/-- `{2, 4, 8, 16, 32}` does not split into two product-free sets. -/
theorem split_five (A B : Set ℕ) (h : A ∪ B = {2, 4, 8, 16, 32}) :
    ¬ (ProductFree A ∧ ProductFree B) := by
  -- >>> GAP g12 (gate): prove it for every split.
  sorry -- GAP
  -- <<< GAP g12

end ProductFreeSets
