-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# BoundTheHead
Core item for lesson 35-03. You write the statement `Bounded a`: "one number bounds the size of
every term of `a`". The theorems below test it on sequences whose answer you know, and then you
prove that a sequence with a limit is bounded. The band around the limit takes care of the terms
from some index on; `prefix_bounded`, supplied with its proof, takes care of finitely many terms.
How do you combine the two bounds into one that covers every index?
-/
namespace BoundTheHead

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The alternating sequence `1, -1, 1, -1, …`. -/
def alt (n : ℕ) : ℝ := if n % 2 = 0 then 1 else -1

/-- The counting sequence `0, 1, 2, …`, as real numbers. -/
noncomputable def counting (n : ℕ) : ℝ := n

/-- The sequence `0, -1, -2, …`, as real numbers. -/
noncomputable def below (n : ℕ) : ℝ := -(n : ℝ)

/-- The first `N` terms of any sequence are bounded in size: finitely many numbers have a largest
one. Proved by induction on `N`: no terms need the bound `0`; one more term needs the larger of
the old bound and that term's size. -/
theorem prefix_bounded (a : ℕ → ℝ) (N : ℕ) : ∃ C, ∀ n < N, |a n| ≤ C := by
  induction N with
  | zero =>
    use 0
    intro n hn
    omega
  | succ k ih =>
    obtain ⟨C, hC⟩ := ih
    use max C (abs (a k))
    intro n hn
    by_cases hnk : n < k
    · have h₁ := hC n hnk
      have h₂ := le_max_left C (abs (a k))
      linarith
    · have e : n = k := by omega
      rw [e]
      exact le_max_right C (abs (a k))

/-- `Bounded a`, read "a is bounded": one number is at least the size of every term of `a`. -/
-- >>> GAP s1 (core): one number C with |a n| ≤ C for every index n.
def Bounded (a : ℕ → ℝ) : Prop :=
  ∃ C, ∃ N : ℕ, ∀ n ≥ N, abs (a n) ≤ C
-- <<< GAP s1

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-! ## Your statement, tested on sequences whose answer you know -/

/-- Every constant sequence is bounded. -/
theorem holds_const (c : ℝ) : Bounded (fun _ => c) := by
  -- >>> GAP g1 (core): which number bounds c, c, c, …?
  use abs c, 0
  intro n _
  exact le_refl (abs c)
  -- <<< GAP g1

/-- The alternating sequence is bounded, though it has no limit. -/
theorem holds_alt : Bounded alt := by
  -- >>> GAP g2 (core): every term has size 1; split on whether n is even.
  use 1, 0
  intro n _
  by_cases h : n % 2 = 0
  · simp [alt, h]
  · simp [alt, h]
  -- <<< GAP g2

/-- The counting sequence is not bounded. -/
theorem kills_counting : ¬ Bounded counting := by
  -- >>> GAP g3 (core): a term past any proposed bound.
  intro h
  obtain ⟨C, N, hC⟩ := h
  obtain ⟨M, hM⟩ := exists_nat_gt C
  have h₁ := hC (max N M) (le_max_left N M)
  have hm : (M : ℝ) ≤ (max N M : ℕ) := by exact_mod_cast le_max_right N M
  rw [counting, abs_of_nonneg (by positivity)] at h₁
  linarith
  -- <<< GAP g3

/-- `0, -1, -2, …` is not bounded either: an upper bound alone is not enough. -/
theorem kills_below : ¬ Bounded below := by
  -- >>> GAP g4 (core): the same move, for terms that fall instead of climb.
  intro h
  obtain ⟨C, N, hC⟩ := h
  obtain ⟨M, hM⟩ := exists_nat_gt C
  have h₁ := hC (max N M) (le_max_left N M)
  have hm : (M : ℝ) ≤ (max N M : ℕ) := by exact_mod_cast le_max_right N M
  rw [below, abs_neg, abs_of_nonneg (by positivity)] at h₁
  linarith
  -- <<< GAP g4

/-! ## A sequence with a limit is bounded -/

/-- A sequence with a limit is bounded. -/
theorem bounded_of_tendsTo (a : ℕ → ℝ) (L : ℝ) (h : TendsTo a L) : Bounded a := by
  -- >>> GAP g5 (core): bound the tail with the band of half-width 1, the head with prefix_bounded.
  obtain ⟨N, hN⟩ := h 1 (by norm_num)
  use abs L + 1, N
  intro n hn
  have h₁ := hN n hn
  have h₂ := abs_sub_abs_le_abs_sub (a n) L
  linarith
  -- <<< GAP g5

/-- A bounded sequence has one number that bounds the size of every term, at every index, the
first terms included. -/
theorem bounds_every_term {a : ℕ → ℝ} (h : Bounded a) : ∃ C, ∀ n, |a n| ≤ C := by
  -- >>> GAP g6 (core): one bound for every index, the first terms included.
  obtain ⟨C, N, hC⟩ := h
  exact ⟨C, fun n => hC n (by omega)⟩
  -- <<< GAP g6

/-- Witness: the hypothesis of `bounded_of_tendsTo` can hold. The constant sequence `2, 2, 2, …`
tends to `2`: every term is at distance `0` from `2`, below every tolerance. -/
theorem bounded_of_tendsTo_witness : Bounded (fun _ : ℕ => (2 : ℝ)) :=
  bounded_of_tendsTo (fun _ => 2) 2 (fun ε hε => ⟨0, fun n _ => by simp [hε]⟩)

/-- Witness: the hypothesis of `bounds_every_term` can hold. A constant sequence is bounded. -/
theorem bounds_every_term_witness : ∃ C, ∀ n, |(fun _ : ℕ => (2 : ℝ)) n| ≤ C :=
  bounds_every_term (holds_const 2)

end BoundTheHead
