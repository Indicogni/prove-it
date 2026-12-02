-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# FixedThreshold
Lesson 35-00's error. The proof picks the threshold `N = 100` without looking at the tolerance
`ε`, then stops. Read the goal Lean is left with: is it true for every `ε > 0`?
-/
namespace FixedThreshold

def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

theorem recip_fixed_threshold : TendsTo recip 0 := by
  intro ε hε -- @at s1
  use 100 -- @at s2
  intro n hn -- @at s3
  rw [recip, sub_zero] -- @at s4

end FixedThreshold
