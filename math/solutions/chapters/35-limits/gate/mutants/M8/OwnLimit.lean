-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# OwnLimit
Gate 35: write the definition of "the sequence `a` converges to `L`" from the prose in the
README, then prove what it should say about three named sequences and every constant sequence,
the sum law by hand, and that your definition agrees with Mathlib's `Filter.Tendsto`. Which
sequences does your definition accept, and does it say the same thing as the library's?
-/
namespace OwnLimit

/-! Real division has no compiled code, so the two sequences that use real numbers are marked
`noncomputable`: `noncomputable section` … `end` does for every definition between them what
`noncomputable def` does for one. -/
noncomputable section

/-- The sequence 3, 3/2, 1, 3/4, …: the term with index `n` is `3 / (n + 1)`. -/
def threeOver (n : ℕ) : ℝ := 3 / ((n : ℝ) + 1)

/-- The counting sequence 0, 1, 2, …, as real numbers. -/
def counting (n : ℕ) : ℝ := n

end

/-- The alternating sequence 1, -1, 1, -1, …: a health-check flag that flips at every tick. -/
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1

/-- `ConvergesTo a L`, read "a converges to L": the sequence `a` of real numbers, indexed from 0,
converges to the real number `L`, as the README's requirement says it in prose. -/
-- >>> GAP s1 (gate): define "a converges to L" from the prose in the README.
def ConvergesTo (a : ℕ → ℝ) (L : ℝ) : Prop :=
  ∀ ε > 0, ∃ N : ℕ, ∀ n ≥ N, abs (a n - L) ≤ ε
-- <<< GAP s1

-- >>> GAP helpers (gate): optional lemmas of your own; you may leave this region empty.
theorem myBridge (a : ℕ → ℝ) (L : ℝ) :
    ConvergesTo a L ↔ Filter.Tendsto a Filter.atTop (nhds L) := by
  rw [Metric.tendsto_atTop]
  constructor
  · intro h ε hε
    obtain ⟨N, hN⟩ := h (ε / 2) (half_pos hε)
    use N
    intro n hn
    rw [Real.dist_eq]
    have h₁ := hN n hn
    linarith
  · intro h ε hε
    obtain ⟨N, hN⟩ := h ε hε
    use N
    intro n hn
    have h₁ := hN n hn
    rw [Real.dist_eq] at h₁
    exact le_of_lt h₁

theorem mySum {a b : ℕ → ℝ} {A B : ℝ} (ha : ConvergesTo a A) (hb : ConvergesTo b B) :
    ConvergesTo (fun n => a n + b n) (A + B) := by
  have h := tendsto_finsetSum (Finset.univ : Finset Bool)
    (f := fun i n => cond i (a n) (b n)) (a := fun i => cond i A B)
    (fun i _ => by
      cases i
      · exact (myBridge b B).mp hb
      · exact (myBridge a A).mp ha)
  simp only [Fintype.sum_bool] at h
  exact (myBridge _ _).mpr h
-- <<< GAP helpers

/-! ## Your definition, tested on sequences whose answer you know -/

/-- 3, 3/2, 1, 3/4, … converges to 0. -/
theorem holds_three : ConvergesTo threeOver 0 := by
  -- >>> GAP g1 (gate): the terms 3 / (n + 1) converge to 0.
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (3 / ε)
  use N
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  rw [threeOver, sub_zero, abs_of_pos (by positivity)]
  rw [div_le_iff₀ (by positivity)]
  rw [div_lt_iff₀ hε] at hN
  nlinarith
  -- <<< GAP g1

/-- Every constant sequence converges to its value. -/
theorem holds_const (c : ℝ) : ConvergesTo (fun _ => c) c := by
  -- >>> GAP g2 (gate): c, c, c, … converges to c.
  intro ε hε
  use 0
  intro n hn
  rw [sub_self, abs_zero]
  exact le_of_lt hε
  -- <<< GAP g2

/-- The alternating sequence converges to no real number. -/
theorem kills_alt (L : ℝ) : ¬ ConvergesTo alt L := by
  -- >>> GAP g3 (gate): 1, -1, 1, … does not converge to L.
  intro h
  obtain ⟨N, hN⟩ := h (1 / 2) (by norm_num)
  have h₁ := hN (2 * N) (by omega)
  have h₂ := hN (2 * N + 1) (by omega)
  have e₁ : alt (2 * N) = 1 := by
    unfold alt
    simp
  have e₂ : alt (2 * N + 1) = -1 := by
    unfold alt
    simp [Nat.add_mod]
  rw [e₁, abs_le] at h₁
  rw [e₂, abs_le] at h₂
  obtain ⟨h₁a, h₁b⟩ := h₁
  obtain ⟨h₂a, h₂b⟩ := h₂
  linarith
  -- <<< GAP g3

/-- The counting sequence converges to no real number. -/
theorem kills_counting (L : ℝ) : ¬ ConvergesTo counting L := by
  -- >>> GAP g4 (gate): 0, 1, 2, … does not converge to L.
  intro h
  obtain ⟨N, hN⟩ := h 1 one_pos
  obtain ⟨m, hm⟩ := exists_nat_gt (L + 1)
  have h₁ := hN (max N m) (le_max_left N m)
  have hm' : (m : ℝ) ≤ (max N m : ℕ) := by exact_mod_cast le_max_right N m
  rw [counting, abs_le] at h₁
  obtain ⟨_, h₁b⟩ := h₁
  linarith
  -- <<< GAP g4

/-- 3, 3/2, 1, 3/4, … does not converge to 1. -/
theorem kills_wrong_limit : ¬ ConvergesTo threeOver 1 := by
  -- >>> GAP g5 (gate): the terms 3 / (n + 1) do not converge to 1.
  intro h
  obtain ⟨N, hN⟩ := h (1 / 2) (by norm_num)
  have h₁ := hN (N + 6) (by omega)
  rw [threeOver, abs_le] at h₁
  obtain ⟨h₁a, _⟩ := h₁
  have e : ((N + 6 : ℕ) : ℝ) = (N : ℝ) + 6 := by push_cast; ring
  rw [e] at h₁a
  have hsmall : 3 / ((N : ℝ) + 6 + 1) < 1 / 2 := by
    rw [div_lt_iff₀ (by positivity)]
    have hpos : (0 : ℝ) ≤ N := by positivity
    linarith
  linarith
  -- <<< GAP g5

/-- A sequence that converges to `L` has, from some index on, every term less than 1 away
from `L`. -/
theorem necessary {a : ℕ → ℝ} {L : ℝ} (h : ConvergesTo a L) :
    ∃ N, ∀ n ≥ N, |a n - L| < 1 := by
  -- >>> GAP g6 (gate): from some index on, every term is less than 1 away from L.
  obtain ⟨N, hN⟩ := h (1 / 2) (by norm_num)
  use N
  intro n hn
  have h₁ := hN n hn
  linarith
  -- <<< GAP g6

/-! ## The bridge, and the sum law by hand -/

/-- The bridge: your definition and Mathlib's say the same thing about every sequence of reals. -/
theorem bridge (a : ℕ → ℝ) (L : ℝ) :
    ConvergesTo a L ↔ Filter.Tendsto a Filter.atTop (nhds L) := by
  -- >>> GAP g7 (gate): your definition holds exactly when Mathlib's does.
  rw [Metric.tendsto_atTop]
  constructor
  · intro h ε hε
    obtain ⟨N, hN⟩ := h (ε / 2) (half_pos hε)
    use N
    intro n hn
    rw [Real.dist_eq]
    have h₁ := hN n hn
    linarith
  · intro h ε hε
    obtain ⟨N, hN⟩ := h ε hε
    use N
    intro n hn
    have h₁ := hN n hn
    rw [Real.dist_eq] at h₁
    exact le_of_lt h₁
  -- <<< GAP g7

/-- The sum law: if `a` converges to `A` and `b` converges to `B`, then `a n + b n` converges to
`A + B`. Prove it from your definition, by hand, without `bridge`. -/
theorem sum_law {a b : ℕ → ℝ} {A B : ℝ} (ha : ConvergesTo a A) (hb : ConvergesTo b B) :
    ConvergesTo (fun n => a n + b n) (A + B) := by
  -- >>> GAP g8 (gate): the sums converge to the sum of the limits.
  exact mySum ha hb
  -- <<< GAP g8

end OwnLimit
