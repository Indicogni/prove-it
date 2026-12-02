-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# SwappedFails
Lesson 35-01, the swapped definition. `TendsTo'` puts `∃ N` before `∀ ε > 0`: one threshold must
serve every tolerance. The theorem below says that the reciprocal sequence does not tend to `0` in
that sense. Suppose someone hands you such an `N`: which tolerance, and which index, would you
test it with?
-/
namespace SwappedFails

/-- The swapped definition: one threshold `N`, chosen first, must work for every tolerance `ε`.
It elaborates, and it is not the definition of a limit. -/
def TendsTo' (a : ℕ → ℝ) (L : ℝ) : Prop := ∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- Under the swapped definition, the reciprocal sequence does not tend to `0`. -/
theorem recip_not_tendsTo' : ¬ TendsTo' recip 0 := by
  rintro ⟨N, hN⟩ -- @at w1
  have h := hN (1 / ((N : ℝ) + 1)) (by positivity) N (le_refl N) -- @at w2
  rw [recip, sub_zero, abs_of_pos (by positivity)] at h -- @at w3
  exact lt_irrefl _ h -- @at w4

end SwappedFails
