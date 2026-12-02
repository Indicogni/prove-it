-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# BorrowTheLibrary
Warm-up for lesson 35-04. Lesson 35-01 proved from the definition, step by step, that the
reciprocal sequence tends to 0. Mathlib already knows the same fact about its own `Tendsto`, and
the bridge below connects the two definitions. Can you get the chapter's `TendsTo recip 0` without
choosing a single threshold?
-/
namespace BorrowTheLibrary

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. It models the textbook ε–N definition for
sequences of real numbers indexed by `ℕ`, starting at index 0. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`: the term with index `n` is `1 / (n + 1)`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

open Filter

/-- The bridge of lesson 35-04: the chapter's definition and Mathlib's say the same thing about
every sequence of real numbers. Supplied with its proof. -/
theorem tendsTo_iff_tendsto (a : ℕ → ℝ) (L : ℝ) :
    TendsTo a L ↔ Tendsto a atTop (nhds L) := by
  rw [Metric.tendsto_atTop]
  constructor
  · intro h ε hε
    obtain ⟨N, hN⟩ := h ε hε
    use N
    intro n hn
    rw [Real.dist_eq]
    exact hN n hn
  · intro h ε hε
    obtain ⟨N, hN⟩ := h ε hε
    use N
    intro n hn
    rw [← Real.dist_eq]
    exact hN n hn

/-- The reciprocal sequence tends to `0`, borrowed from Mathlib. -/
theorem recip_tendsTo_zero' : TendsTo recip 0 :=
  -- >>> GAP g1 (warm-up): one term that crosses the bridge and hands over Mathlib's fact.
  (tendsTo_iff_tendsto recip 0).mpr tendsto_one_div_add_atTop_nhds_zero_nat
  -- <<< GAP g1

end BorrowTheLibrary
