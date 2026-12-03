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
# CountingGateTwin
Gate 34 twin: four counting laws, parallel to the gate's. Six times the sum of the squares up to
`n`. Row `n + 1` of Pascal's triangle adds up to twice row `n`. Among more natural numbers than
remainders, two leave the same remainder: you write what "share a remainder" means on `ℕ`, and
theorems with known answers test your definition. Part 4a counts the places on teams of three
two ways. Part 4b: in a finite graph whose degrees add up to an even number and are all odd, the
number of vertices is even; the degree sum is given to you as the hypothesis `hs`. Which counting
move does each part need?
-/
namespace CountingGateTwin

/-- Three natural numbers for part 3: 2, 4 and 9. -/
def threeNumbers : Finset ℕ := {2, 4, 9}

/-- Four natural numbers for part 3, one of them 0: 0, 3, 6 and 10. -/
def withZero : Finset ℕ := {0, 3, 6, 10}

/-- Two different elements of `s` leave the same remainder after division by `n`. -/
-- >>> GAP s1 (gate): define "two different elements of s leave the same remainder mod n".
def SharesRemainder (s : Finset ℕ) (n : ℕ) : Prop :=
  ∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ x % n = y % n
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
-- <<< GAP helpers

/-! ## Part 1. Squares -/

/-- Six times `0 ^ 2 + 1 ^ 2 + … + n ^ 2` is `n * (n + 1) * (2 * n + 1)`. -/
theorem sum_sq (n : ℕ) :
    6 * ∑ i ∈ Finset.range (n + 1), i ^ 2 = n * (n + 1) * (2 * n + 1) := by
  -- >>> GAP g1 (gate): prove it for every n.
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    ring
  -- <<< GAP g1

/-! ## Part 2. Two rows of Pascal's triangle -/

/-- Row `n + 1` of Pascal's triangle adds up to twice row `n`. -/
theorem row_sum_double (n : ℕ) :
    ∑ k ∈ Finset.range (n + 2), (n + 1).choose k = 2 * ∑ k ∈ Finset.range (n + 1), n.choose k := by
  -- >>> GAP g2 (gate): prove it for every n; Pascal's rule is allowed.
  rw [Finset.sum_range_succ', Nat.choose_zero_right]
  simp only [Nat.choose_succ_succ', Finset.sum_add_distrib]
  rw [Finset.sum_range_succ (fun k => n.choose (k + 1)), Nat.choose_succ_self, add_zero]
  rw [Finset.sum_range_succ' (fun k => n.choose k), Nat.choose_zero_right]
  omega
  -- <<< GAP g2

/-! ## Part 3. Remainders: your definition, tested -/

/-- 2 and 9 leave the same remainder mod 7. -/
theorem holds_ref : SharesRemainder threeNumbers 7 := by
  -- >>> GAP g3 (gate): find the two elements.
  unfold SharesRemainder threeNumbers
  decide
  -- <<< GAP g3

/-- 6 and 10 leave the same remainder mod 4. -/
theorem holds_zero : SharesRemainder withZero 4 := by
  -- >>> GAP g4 (gate): find the two elements.
  unfold SharesRemainder withZero
  decide
  -- <<< GAP g4

/-- 0, 1, 2 and 3 leave four different remainders mod 4. -/
theorem kills_m1 : ¬ SharesRemainder {0, 1, 2, 3} 4 := by
  -- >>> GAP g5 (gate): no two of them share a remainder.
  unfold SharesRemainder
  decide
  -- <<< GAP g5

/-- A set with one element has no two different elements. -/
theorem kills_single : ¬ SharesRemainder {5} 2 := by
  -- >>> GAP g6 (gate): there is only one element.
  unfold SharesRemainder
  decide
  -- <<< GAP g6

/-- 4 and 5 have the same quotient by 2, and different remainders. -/
theorem kills_m2 : ¬ SharesRemainder {4, 5} 2 := by
  -- >>> GAP g7 (gate): their remainders differ.
  unfold SharesRemainder
  decide
  -- <<< GAP g7

/-- 1 and 2 leave different remainders mod 5, although `1 - 2` is 0 on `ℕ`. -/
theorem kills_m3 : ¬ SharesRemainder {1, 2} 5 := by
  -- >>> GAP g8 (gate): their remainders differ.
  unfold SharesRemainder
  decide
  -- <<< GAP g8

/-- Pigeonhole: among more than `n` natural numbers, two leave the same remainder mod `n`. -/
theorem holds_family (s : Finset ℕ) (n : ℕ) (hn : 0 < n) (hs : n < s.card) :
    SharesRemainder s n := by
  -- >>> GAP g9 (gate): every s and n at once.
  unfold SharesRemainder
  exact Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range n) (f := fun z => z % n)
    (by rw [Finset.card_range]; exact hs)
    (by
      intro z _
      simp only [Finset.coe_range, Set.mem_Iio]
      exact Nat.mod_lt z hn)
  -- <<< GAP g9

/-- The numbers 0, 1, …, n − 1 leave `n` different remainders mod `n`. -/
theorem kills_family (n : ℕ) : ¬ SharesRemainder (Finset.range n) n := by
  -- >>> GAP g10 (gate): every n at once; each of these numbers is its own remainder.
  unfold SharesRemainder
  rintro ⟨x, hx, y, hy, hne, h⟩
  rw [Finset.mem_range] at hx hy
  rw [Nat.mod_eq_of_lt hx, Nat.mod_eq_of_lt hy] at h
  exact hne h
  -- <<< GAP g10

/-! ## Part 4a. Places on teams, counted two ways -/

/-- A finite set of teams, each with three members in `players`: the players' numbers of teams add
up to three times the number of teams. -/
theorem places_counted_two_ways {P T : Type} [DecidableEq P] (players : Finset P)
    (teams : Finset T) (members : T → Finset P) (hsub : ∀ t ∈ teams, members t ⊆ players)
    (hthree : ∀ t ∈ teams, (members t).card = 3) :
    ∑ p ∈ players, (teams.filter (fun t => p ∈ members t)).card = 3 * teams.card := by
  -- >>> GAP g11 (gate): count the pairs (player, team the player is on) two ways.
  simp only [Finset.card_filter]
  rw [Finset.sum_comm]
  have h3 : ∀ t ∈ teams, (∑ p ∈ players, if p ∈ members t then 1 else 0) = 3 := by
    intro t ht
    rw [Finset.sum_ite_mem, Finset.inter_eq_right.mpr (hsub t ht), ← Finset.card_eq_sum_ones,
      hthree t ht]
  rw [Finset.sum_congr rfl h3, Finset.sum_const, smul_eq_mul, mul_comm]
  -- <<< GAP g11

/-! ## Part 4b. Every degree odd -/

/-- In a finite graph whose degrees add up to `2 * m` and are all odd, the number of vertices is
even. -/
theorem all_odd_even_card {V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] (m : ℕ)
    (hs : ∑ v, G.degree v = 2 * m) (h : ∀ v, Odd (G.degree v)) (hV : 0 < Fintype.card V) :
    Even (Fintype.card V) := by
  -- >>> GAP g12 (gate): prove it for every finite graph.
  have hv : ∀ v, G.degree v % 2 = 1 := fun v => Nat.odd_iff.mp (h v)
  have hmod := Finset.sum_nat_mod Finset.univ 2 (fun v => G.degree v)
  simp only [hv] at hmod
  rw [← Finset.card_univ, Finset.card_eq_sum_ones, Nat.even_iff]
  rw [hs] at hmod
  omega
  -- <<< GAP g12

end CountingGateTwin
