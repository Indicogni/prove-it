-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# PickTheThreshold
Core item for lesson 35-01. The sequence `1/3, 3/4, 1, 7/6, …` climbs toward `2`. Prove from the
chapter's definition that it tends to `2`. How far is each term from `2`, and which threshold
does that distance ask for?
-/
namespace PickTheThreshold

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The sequence `1/3, 3/4, 1, 7/6, …`: the term with index `n` is `(2 * n + 1) / (n + 3)`. -/
noncomputable def fracSeq (n : ℕ) : ℝ := (2 * (n : ℝ) + 1) / ((n : ℝ) + 3)

-- >>> GAP helpers (core): lemmas of your own, if you want them.
/-- How far each term is below `2`. -/
theorem fracSeq_gap (n : ℕ) : 2 - fracSeq n = 5 / ((n : ℝ) + 3) := by
  rw [fracSeq]
  field_simp
  ring
-- <<< GAP helpers

/-- The sequence `(2 * n + 1) / (n + 3)` tends to `2`. -/
theorem fracSeq_tendsTo_two : TendsTo fracSeq 2 := by
  -- >>> GAP g1 (core): from the distance to 2, choose N; then bound every term from N on.
  intro ε hε
  obtain ⟨N, hN⟩ := exists_nat_gt (5 / ε)
  use N
  intro n hn
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn
  have hg := fracSeq_gap n
  have hpos : 0 < 5 / ((n : ℝ) + 3) := by positivity
  have hsmall : 5 / ((n : ℝ) + 3) < ε := by
    rw [div_lt_iff₀ (by positivity)]
    rw [div_lt_iff₀ hε] at hN
    nlinarith
  rw [abs_sub_lt_iff]
  constructor
  · linarith
  · linarith
  -- <<< GAP g1

end PickTheThreshold
