-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# DischargeTheHypotheses
Core for lesson 35-05. Monotone convergence, `tendsto_atTop_ciSup`, says that a sequence which
never goes down and is bounded above tends to its least upper bound `⨆ n, rise n`. The rising
sequence `0, 1, 4/3, 3/2, …` never goes down (proved below), and it tends to `2` (also proved
below). Two things are left: show that it is bounded above, and then use the tool to show that its
least upper bound is `2`. Which bound will you name, and which fact about limits ties the two
limits together?
-/
namespace DischargeTheHypotheses

open Filter

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The rising sequence `0, 1, 4/3, 3/2, …`: the term with index `n` is `2 * n / (n + 1)`, in `ℝ`. -/
noncomputable def rise (n : ℕ) : ℝ := 2 * n / ((n : ℝ) + 1)

/-- The bridge of lesson 35-04: the chapter's definition and Mathlib's say the same thing about
every sequence of real numbers. -/
theorem tendsTo_iff_tendsto (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Tendsto a atTop (nhds L) := by
  rw [Metric.tendsto_atTop]
  rfl

/-- The rising sequence never goes down: the first hypothesis of monotone convergence. -/
theorem rise_mono : Monotone rise := by
  intro m n hmn
  have h : (m : ℝ) ≤ n := by exact_mod_cast hmn
  rw [rise, rise, div_le_div_iff₀ (by positivity) (by positivity)]
  nlinarith

/-- The rising sequence tends to `2`, by the chapter's definition. -/
theorem rise_tendsTo_two : TendsTo rise 2 := by
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (2 / ε)
  use N
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  have e : rise n - 2 = -(2 / ((n : ℝ) + 1)) := by
    rw [rise]
    field_simp
    ring
  rw [e, abs_neg, abs_of_pos (by positivity), div_lt_iff₀ (by positivity)]
  rw [div_lt_iff₀ hε] at hN
  nlinarith

/-- The rising sequence is bounded above: the second hypothesis of monotone convergence. -/
theorem rise_bdd : BddAbove (Set.range rise) := by
  -- >>> GAP g1 (core): name an upper bound, then show every term of the sequence is below it.
  refine ⟨2, ?_⟩
  rintro _ ⟨n, rfl⟩
  rw [rise, div_le_iff₀ (by positivity)]
  linarith
  -- <<< GAP g1

/-- The least upper bound of the rising sequence is `2`. -/
theorem rise_sup : (⨆ n : ℕ, rise n) = 2 := by
  -- >>> GAP g2 (core): the sequence tends to its supremum and to 2; a limit is unique.
  exact tendsto_nhds_unique (tendsto_atTop_ciSup rise_mono rise_bdd)
    ((tendsTo_iff_tendsto rise 2).mp rise_tendsTo_two)
  -- <<< GAP g2

end DischargeTheHypotheses
