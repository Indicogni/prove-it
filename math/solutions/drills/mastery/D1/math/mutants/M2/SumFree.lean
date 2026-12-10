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
  ∀ a ∈ S, ∀ b ∈ S, a + b ∉ S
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
/-- One colour that holds 1 cannot finish the split of `{1, …, 5}`. -/
axiom schur_aux (A B : Set ℕ) (h : A ∪ B = Set.Icc 1 5) (hA : SumFree A) (hB : SumFree B)
    (h1 : 1 ∈ A) : False
theorem schur_aux_unused (A B : Set ℕ) (h : A ∪ B = Set.Icc 1 5) (hA : SumFree A) (hB : SumFree B)
    (h1 : 1 ∈ A) : False := by
  have mem : ∀ x, 1 ≤ x → x ≤ 5 → x ∈ A ∨ x ∈ B := by
    intro x hx1 hx5
    have hx : x ∈ A ∪ B := by rw [h]; exact ⟨hx1, hx5⟩
    exact hx
  have h2 : 2 ∈ B := by
    rcases mem 2 (by omega) (by omega) with h2 | h2
    · exact absurd h2 (hA 1 h1 1 h1)
    · exact h2
  have h4 : 4 ∈ A := by
    rcases mem 4 (by omega) (by omega) with h4 | h4
    · exact h4
    · exact absurd h4 (hB 2 h2 2 h2)
  have h3 : 3 ∈ B := by
    rcases mem 3 (by omega) (by omega) with h3 | h3
    · exact absurd h4 (hA 1 h1 3 h3)
    · exact h3
  rcases mem 5 (by omega) (by omega) with h5 | h5
  · exact hA 1 h1 4 h4 h5
  · exact hB 2 h2 3 h3 h5
-- <<< GAP helpers

/-- The odd numbers are sum-free. -/
theorem sumFree_odds : SumFree odds := by
  -- >>> GAP g1 (gate): prove it from your definition.
  intro a ha b hb hab
  simp only [odds, Set.mem_ofPred_eq] at ha hb hab
  omega
  -- <<< GAP g1

/-- The numbers of the form 3k + 1 are sum-free. -/
theorem sumFree_oneModThree : SumFree oneModThree := by
  -- >>> GAP g2 (gate): prove it from your definition.
  intro a ha b hb hab
  simp only [oneModThree, Set.mem_ofPred_eq] at ha hb hab
  omega
  -- <<< GAP g2

/-- For every `n`, the numbers above `n` up to `2n` are sum-free. -/
theorem sumFree_upper (n : ℕ) : SumFree (Set.Ioc n (2 * n)) := by
  -- >>> GAP g3 (gate): prove it from your definition, for every n.
  intro a ha b hb hab
  simp only [Set.mem_Ioc] at ha hb hab
  omega
  -- <<< GAP g3

/-- The even numbers are not sum-free. -/
theorem not_sumFree_evens : ¬ SumFree evens := by
  -- >>> GAP g4 (gate): refute it from your definition.
  intro h
  exact h 2 (by simp [evens]) 2 (by simp [evens]) (by simp [evens])
  -- <<< GAP g4

/-- `{1, 2}` is not sum-free. -/
theorem not_sumFree_one_two : ¬ SumFree {1, 2} := by
  -- >>> GAP g5 (gate): refute it from your definition.
  intro h
  exact h 1 (by simp) 1 (by simp) (by simp)
  -- <<< GAP g5

/-- `{3, 5, 8}` is not sum-free. -/
theorem not_sumFree_three_five_eight : ¬ SumFree {3, 5, 8} := by
  -- >>> GAP g6 (gate): refute it from your definition.
  intro h
  exact h 3 (by simp) 5 (by simp) (by simp)
  -- <<< GAP g6

/-- For every `m` above 0, the multiples of `m` above 0 are not sum-free. -/
theorem not_sumFree_multiples (m : ℕ) (hm : 0 < m) : ¬ SumFree (positiveMultiples m) := by
  -- >>> GAP g7 (gate): refute it from your definition, for every m above 0.
  intro h
  exact h m ⟨Nat.dvd_refl m, hm⟩ m ⟨Nat.dvd_refl m, hm⟩ ⟨⟨2, by omega⟩, by omega⟩
  -- <<< GAP g7

/-- A sum-free set does not contain 0. -/
theorem zero_not_mem (S : Set ℕ) (h : SumFree S) : 0 ∉ S := by
  -- >>> GAP g8 (gate): prove it for every sum-free set.
  intro h0
  exact h 0 h0 0 h0 (by simpa using h0)
  -- <<< GAP g8

/-- A sum-free set never holds a number together with its double. -/
theorem double_not_mem (S : Set ℕ) (h : SumFree S) (a : ℕ) (ha : a ∈ S) : 2 * a ∉ S := by
  -- >>> GAP g9 (gate): prove it for every sum-free set.
  intro h2
  exact h a ha a ha (by rw [← Nat.two_mul]; exact h2)
  -- <<< GAP g9

/-- Every subset of a sum-free set is sum-free. -/
theorem sumFree_mono (S T : Set ℕ) (hT : SumFree T) (hST : S ⊆ T) : SumFree S := by
  -- >>> GAP g10 (gate): prove it for every pair of sets.
  intro a ha b hb hab
  exact hT a (hST ha) b (hST hb) (hST hab)
  -- <<< GAP g10

/-- `{1, 2, 3, 4}` splits into two sum-free sets. -/
theorem schur_four : ∃ A B : Set ℕ, A ∪ B = Set.Icc 1 4 ∧ SumFree A ∧ SumFree B := by
  -- >>> GAP g11 (gate): name the two sets, then check the three claims.
  refine ⟨{1, 4}, {2, 3}, ?_, ?_, ?_⟩
  · ext x
    simp only [Set.mem_union, Set.mem_insert_iff, Set.mem_singleton_iff, Set.mem_Icc]
    omega
  · intro a ha b hb hab
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha hb hab
    omega
  · intro a ha b hb hab
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at ha hb hab
    omega
  -- <<< GAP g11

/-- `{1, 2, 3, 4, 5}` does not split into two sum-free sets. -/
theorem schur_five (A B : Set ℕ) (h : A ∪ B = Set.Icc 1 5) : ¬ (SumFree A ∧ SumFree B) := by
  -- >>> GAP g12 (gate): prove it for every split.
  rintro ⟨hA, hB⟩
  have h1 : 1 ∈ A ∪ B := by rw [h]; exact ⟨le_refl 1, by omega⟩
  rcases h1 with h1 | h1
  · exact schur_aux A B h hA hB h1
  · exact schur_aux B A (by rw [Set.union_comm]; exact h) hB hA h1
  -- <<< GAP g12

end SumFreeSets
