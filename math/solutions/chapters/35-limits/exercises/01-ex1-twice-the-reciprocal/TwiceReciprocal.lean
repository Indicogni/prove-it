-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# TwiceReciprocal
Warm-up for lesson 35-01. The sequence `2, 1, 2/3, 1/2, …` is twice the reciprocal sequence, term
by term. Prove from the chapter's definition that it tends to `0`. Does the worked proof's
threshold, a natural number above `1 / ε`, still work, and if not, which threshold does?
-/
namespace TwiceReciprocal

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- Twice the reciprocal sequence: `2, 1, 2/3, 1/2, …`, the term with index `n` being
`2 / (n + 1)`. -/
noncomputable def twoOver (n : ℕ) : ℝ := 2 / ((n : ℝ) + 1)

/-- Twice the reciprocal sequence tends to `0`. -/
theorem twoOver_tendsTo_zero : TendsTo twoOver 0 := by
  -- >>> GAP g1 (warm-up): take ε, choose N from ε, take n, then clear the fractions.
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (2 / ε)
  use N
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  rw [twoOver, sub_zero, abs_of_pos (by positivity), div_lt_iff₀ (by positivity)]
  rw [div_lt_iff₀ hε] at hN
  nlinarith
  -- <<< GAP g1

end TwiceReciprocal
