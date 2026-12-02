-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# CountingNoLimit
Warm-up for lesson 35-03. The counting sequence `0, 1, 2, …` grows past every real number. Prove
from the chapter's definition that it tends to no limit `L` at all. Which tolerance do you pick,
and which index past the threshold do you look at?
-/
namespace CountingNoLimit

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The counting sequence `0, 1, 2, …`: the term with index `n` is `n`, cast to `ℝ`. -/
noncomputable def counting (n : ℕ) : ℝ := n

/-- The term with index `max N M` is at least `M`: that index is past both `N` and `M`. Supplied
with its proof: it moves `M ≤ max N M` from ℕ to ℝ. -/
theorem counting_max_ge (N M : ℕ) : (M : ℝ) ≤ counting (max N M) := by
  rw [counting]
  exact_mod_cast le_max_right N M

/-- The counting sequence has no limit: no real number `L` works. -/
theorem counting_not_tendsTo (L : ℝ) : ¬ TendsTo counting L := by
  -- >>> GAP g1 (warm-up): assume a limit, take ε = 1, then look at an index past N and past L + 1.
  intro h
  obtain ⟨N, hN⟩ := h 1 (by norm_num)
  obtain ⟨M, hM⟩ := exists_nat_gt (L + 1)
  have h₁ := hN (max N M) (le_max_left N M)
  have h₂ := counting_max_ge N M
  rw [abs_sub_lt_iff] at h₁
  linarith [h₁.1]
  -- <<< GAP g1

end CountingNoLimit
