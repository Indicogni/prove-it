-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Init
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
/-!
# CountingGate
Gate 34: four counting laws, each for every `n` or every finite graph. The sum of the first `n`
odd numbers. The sum along row `n` of Pascal's triangle. Among more integers than remainders, two
leave the same remainder: you write what "share a remainder" means, and theorems with known
answers test your definition. In a finite graph, the vertices of odd degree come in an even
number, in two halves: part 4a is the handshake identity for edges given as a finite set, each
with two ends; part 4b is the parity half, with the degree sum of a library graph given to you as
the hypothesis `hs`. Which counting move does each part need?
-/
namespace CountingGate

/-- Three integers for part 3: 1, 5 and 8. -/
def threeNumbers : Finset ℤ := {1, 5, 8}

/-- Three integers for part 3, one of them negative: -3, 2 and 10. -/
def withNegative : Finset ℤ := {-3, 2, 10}

/-- Two different elements of `s` leave the same remainder after division by `n`. -/
-- >>> GAP s1 (gate): define "two different elements of s leave the same remainder mod n".
def SharesResidue (s : Finset ℤ) (n : ℤ) : Prop :=
  ∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ x % n = y % n
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-! ## Part 1. Odd numbers -/

/-- The first `n` odd numbers, `1 + 3 + … + (2n − 1)`, add up to `n` squared. -/
theorem sum_odd (n : ℕ) (hn : 0 < n) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2 := by
  -- >>> GAP g1 (gate): prove it for every n.
  clear hn
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [Finset.sum_range_succ, ih]
    ring
  -- <<< GAP g1

/-! ## Part 2. A row of Pascal's triangle -/

/-- The numbers in row `n` of Pascal's triangle add up to `2 ^ n`. -/
theorem row_sum (n : ℕ) : ∑ k ∈ Finset.range (n + 1), n.choose k = 2 ^ n := by
  -- >>> GAP g2 (gate): prove it for every n; Pascal's rule is allowed.
  induction n with
  | zero => rfl
  | succ m ih =>
    rw [Finset.sum_range_succ', Nat.choose_zero_right]
    simp only [Nat.choose_succ_succ', Finset.sum_add_distrib, ih]
    rw [Finset.sum_range_succ (fun k => m.choose (k + 1)), Nat.choose_succ_self, add_zero]
    rw [Finset.sum_range_succ', Nat.choose_zero_right] at ih
    rw [pow_succ]
    omega
  -- <<< GAP g2

/-! ## Part 3. Remainders: your definition, tested -/

/-- 1 and 5 leave the same remainder mod 4. -/
theorem holds_ref : SharesResidue threeNumbers 4 := by
  -- >>> GAP g3 (gate): find the two elements.
  unfold SharesResidue threeNumbers
  decide
  -- <<< GAP g3

/-- -3 and 2 leave the same remainder mod 5: the remainder of -3 is 2, not -3. -/
theorem holds_neg : SharesResidue withNegative 5 := by
  -- >>> GAP g4 (gate): find the two elements.
  unfold SharesResidue withNegative
  decide
  -- <<< GAP g4

/-- 0, 1 and 2 leave three different remainders mod 3. -/
theorem kills_m1 : ¬ SharesResidue {0, 1, 2} 3 := by
  -- >>> GAP g5 (gate): no two of them share a remainder.
  unfold SharesResidue
  decide
  -- <<< GAP g5

/-- A set with one element has no two different elements. -/
theorem kills_single : ¬ SharesResidue {7} 1 := by
  -- >>> GAP g6 (gate): there is only one element.
  unfold SharesResidue
  decide
  -- <<< GAP g6

/-- 2 and 3 have the same quotient by 2 and different remainders. -/
theorem kills_m2 : ¬ SharesResidue {2, 3} 2 := by
  -- >>> GAP g7 (gate): their remainders differ.
  unfold SharesResidue
  decide
  -- <<< GAP g7

/-- -1 and 1 leave different remainders mod 3: 2 and 1. -/
theorem kills_m3 : ¬ SharesResidue {-1, 1} 3 := by
  -- >>> GAP g8 (gate): their remainders differ.
  unfold SharesResidue
  decide
  -- <<< GAP g8

/-- Pigeonhole: among more than `n` integers, two leave the same remainder mod `n`. -/
theorem holds_family (s : Finset ℤ) (n : ℕ) (hn : 0 < n) (hs : n < s.card) :
    SharesResidue s n := by
  -- >>> GAP g9 (gate): every s and n at once.
  unfold SharesResidue
  obtain ⟨x, hx, y, hy, hne, h⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to
    (t := Finset.range n) (f := fun z => (z % (n : ℤ)).toNat) (by rw [Finset.card_range]; exact hs)
    (by
      intro z _
      simp only [Finset.coe_range, Set.mem_Iio]
      have h1 := Int.emod_lt_of_pos z (by omega : (0 : ℤ) < n)
      have h2 := Int.emod_nonneg z (by omega : (n : ℤ) ≠ 0)
      omega)
  refine ⟨x, hx, y, hy, hne, ?_⟩
  have hx0 := Int.emod_nonneg x (by omega : (n : ℤ) ≠ 0)
  have hy0 := Int.emod_nonneg y (by omega : (n : ℤ) ≠ 0)
  omega
  -- <<< GAP g9

/-- The numbers 0, 1, …, n − 1 leave `n` different remainders mod `n`. -/
theorem kills_family (n : ℕ) :
    ¬ SharesResidue ((Finset.range n).image (fun i : ℕ => (i : ℤ))) n := by
  -- >>> GAP g10 (gate): every n at once; each of these numbers is its own remainder.
  unfold SharesResidue
  rintro ⟨x, hx, y, hy, hne, h⟩
  rw [Finset.mem_image] at hx hy
  obtain ⟨i, hi, rfl⟩ := hx
  obtain ⟨j, hj, rfl⟩ := hy
  rw [Finset.mem_range] at hi hj
  rw [Int.emod_eq_of_lt (by omega) (by omega), Int.emod_eq_of_lt (by omega) (by omega)] at h
  exact hne h
  -- <<< GAP g10

/-! ## Part 4a. The ends of the edges, counted two ways -/

/-- A finite set of edges, each with two ends in `verts`: the degrees (at each vertex, the number
of edges it ends) add up to twice the number of edges. -/
theorem ends_counted_two_ways {V E : Type} [DecidableEq V] (verts : Finset V) (edges : Finset E)
    (ends : E → Finset V) (hsub : ∀ e ∈ edges, ends e ⊆ verts)
    (htwo : ∀ e ∈ edges, (ends e).card = 2) :
    ∑ v ∈ verts, (edges.filter (fun e => v ∈ ends e)).card = 2 * edges.card := by
  -- >>> GAP g11 (gate): count the pairs (vertex, edge it ends) two ways.
  simp only [Finset.card_filter]
  rw [Finset.sum_comm]
  have h2 : ∀ e ∈ edges, (∑ v ∈ verts, if v ∈ ends e then 1 else 0) = 2 := by
    intro e he
    rw [Finset.sum_ite_mem, Finset.inter_eq_right.mpr (hsub e he), ← Finset.card_eq_sum_ones,
      htwo e he]
  rw [Finset.sum_congr rfl h2, Finset.sum_const, smul_eq_mul, mul_comm]
  -- <<< GAP g11

/-! ## Part 4b. Odd degrees -/

/-- In a finite graph whose degrees add up to `2 * m`, the vertices of odd degree come in an even
number. -/
theorem odd_degree_even {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] (m : ℕ)
    (hs : ∑ v, G.degree v = 2 * m) :
    Even (Finset.univ.filter (fun v => Odd (G.degree v))).card := by
  -- >>> GAP g12 (gate): prove it for every finite graph.
  have hv : ∀ v, (if Odd (G.degree v) then 1 else 0) = G.degree v % 2 := by
    intro v
    by_cases h : Odd (G.degree v)
    · simp only [h, ite_true]
      exact (Nat.odd_iff.mp h).symm
    · simp only [h, ite_false]
      exact (Nat.even_iff.mp (Nat.not_odd_iff_even.mp h)).symm
  have hmod := Finset.sum_nat_mod Finset.univ 2 (fun v => G.degree v)
  rw [Finset.card_filter, Nat.even_iff]
  simp only [hv]
  rw [hs] at hmod
  omega
  -- <<< GAP g12

end CountingGate
