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
  ∀ a ∈ S, ∀ b ∈ S, a * b ∉ S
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
/-- One set that holds 2 cannot finish the split of `{2, 4, 8, 16, 32}`. -/
axiom split_aux (A B : Set ℕ) (h : A ∪ B = {2, 4, 8, 16, 32}) (hA : ProductFree A)
    (hB : ProductFree B) (h2 : 2 ∈ A) : False
theorem split_aux_unused (A B : Set ℕ) (h : A ∪ B = {2, 4, 8, 16, 32}) (hA : ProductFree A)
    (hB : ProductFree B) (h2 : 2 ∈ A) : False := by
  have mem : ∀ x, x = 2 ∨ x = 4 ∨ x = 8 ∨ x = 16 ∨ x = 32 → x ∈ A ∨ x ∈ B := by
    intro x hx
    have hx' : x ∈ A ∪ B := by rw [h]; simpa using hx
    exact hx'
  have h4 : 4 ∈ B := by
    rcases mem 4 (by omega) with h4 | h4
    · exact absurd h4 (hA 2 h2 2 h2)
    · exact h4
  have h16 : 16 ∈ A := by
    rcases mem 16 (by omega) with h16 | h16
    · exact h16
    · exact absurd h16 (hB 4 h4 4 h4)
  have h8 : 8 ∈ B := by
    rcases mem 8 (by omega) with h8 | h8
    · exact absurd h16 (hA 2 h2 8 h8)
    · exact h8
  rcases mem 32 (by omega) with h32 | h32
  · exact hA 2 h2 16 h16 h32
  · exact hB 4 h4 8 h8 h32
-- <<< GAP helpers

/-- The numbers of the form 3k + 2 are product-free. -/
theorem productFree_twoModThree : ProductFree twoModThree := by
  -- >>> GAP g1 (gate): prove it from your definition.
  intro a ha b hb hab
  simp only [twoModThree, Set.mem_ofPred_eq] at ha hb hab
  rw [Nat.mul_mod, ha, hb] at hab
  omega
  -- <<< GAP g1

/-- The numbers of the form 4k + 2 are product-free. -/
theorem productFree_twoModFour : ProductFree twoModFour := by
  -- >>> GAP g2 (gate): prove it from your definition.
  intro a ha b hb hab
  simp only [twoModFour, Set.mem_ofPred_eq] at ha hb hab
  rw [Nat.mul_mod, ha, hb] at hab
  omega
  -- <<< GAP g2

/-- For every `n`, the numbers above `n` up to `n * n` are product-free. -/
theorem productFree_upper (n : ℕ) : ProductFree (Set.Ioc n (n * n)) := by
  -- >>> GAP g3 (gate): prove it from your definition, for every n.
  intro a ha b hb hab
  simp only [Set.mem_Ioc] at ha hb hab
  have hm := Nat.mul_le_mul ha.1 hb.1
  simp only [Nat.succ_mul, Nat.mul_succ] at hm
  omega
  -- <<< GAP g3

/-- The even numbers are not product-free. -/
theorem not_productFree_evens : ¬ ProductFree evens := by
  -- >>> GAP g4 (gate): refute it from your definition.
  intro h
  exact h 2 (by simp [evens]) 2 (by simp [evens]) (by simp [evens])
  -- <<< GAP g4

/-- `{2, 4}` is not product-free. -/
theorem not_productFree_two_four : ¬ ProductFree {2, 4} := by
  -- >>> GAP g5 (gate): refute it from your definition.
  intro h
  exact h 2 (by simp) 2 (by simp) (by simp)
  -- <<< GAP g5

/-- `{2, 3, 6}` is not product-free. -/
theorem not_productFree_two_three_six : ¬ ProductFree {2, 3, 6} := by
  -- >>> GAP g6 (gate): refute it from your definition.
  intro h
  exact h 2 (by simp) 3 (by simp) (by simp)
  -- <<< GAP g6

/-- For every `m` above 1, the multiples of `m` above 1 are not product-free. -/
theorem not_productFree_multiples (m : ℕ) (hm : 1 < m) : ¬ ProductFree (multiplesAboveOne m) := by
  -- >>> GAP g7 (gate): refute it from your definition, for every m above 1.
  intro h
  have hmm : 1 < m * m := by
    have := Nat.mul_le_mul hm hm
    omega
  exact h m ⟨Nat.dvd_refl m, hm⟩ m ⟨Nat.dvd_refl m, hm⟩ ⟨Nat.dvd_mul_right m m, hmm⟩
  -- <<< GAP g7

/-- A product-free set does not contain 1. -/
theorem one_not_mem (S : Set ℕ) (h : ProductFree S) : 1 ∉ S := by
  -- >>> GAP g8 (gate): prove it for every product-free set.
  intro h1
  exact h 1 h1 1 h1 (by simpa using h1)
  -- <<< GAP g8

/-- A product-free set never holds a number together with its square. -/
theorem square_not_mem (S : Set ℕ) (h : ProductFree S) (a : ℕ) (ha : a ∈ S) : a * a ∉ S := by
  -- >>> GAP g9 (gate): prove it for every product-free set.
  exact h a ha a ha
  -- <<< GAP g9

/-- Every subset of a product-free set is product-free. -/
theorem productFree_mono (S T : Set ℕ) (hT : ProductFree T) (hST : S ⊆ T) : ProductFree S := by
  -- >>> GAP g10 (gate): prove it for every pair of sets.
  intro a ha b hb hab
  exact hT a (hST ha) b (hST hb) (hST hab)
  -- <<< GAP g10

/-- `{2, 4, 8, 16}` splits into two product-free sets. -/
theorem split_four : ∃ A B : Set ℕ, A ∪ B = {2, 4, 8, 16} ∧ ProductFree A ∧ ProductFree B := by
  -- >>> GAP g11 (gate): name the two sets, then check the three claims.
  refine ⟨{2, 16}, {4, 8}, ?_, ?_, ?_⟩
  · ext x
    simp only [Set.mem_union, Set.mem_insert_iff, Set.mem_singleton_iff]
    omega
  · intro a ha b hb hab
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha hb hab
    rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> omega
  · intro a ha b hb hab
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha hb hab
    rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;> omega
  -- <<< GAP g11

/-- `{2, 4, 8, 16, 32}` does not split into two product-free sets. -/
theorem split_five (A B : Set ℕ) (h : A ∪ B = {2, 4, 8, 16, 32}) :
    ¬ (ProductFree A ∧ ProductFree B) := by
  -- >>> GAP g12 (gate): prove it for every split.
  rintro ⟨hA, hB⟩
  have h2 : 2 ∈ A ∪ B := by rw [h]; simp
  rcases h2 with h2 | h2
  · exact split_aux A B h hA hB h2
  · exact split_aux B A (by rw [Set.union_comm]; exact h) hB hA h2
  -- <<< GAP g12

end ProductFreeSets
