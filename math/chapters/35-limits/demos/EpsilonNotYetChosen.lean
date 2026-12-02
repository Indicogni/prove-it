-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# EpsilonNotYetChosen
Lesson 35-01's second error, about the swapped definition `TendsTo'`, which puts `∃ N` before
`∀ ε > 0`. The proof starts the way the paper proof does: "take `N` above `1 / ε`". Why does
Lean refuse the first line?
-/
namespace EpsilonNotYetChosen

def TendsTo' (a : ℕ → ℝ) (L : ℝ) : Prop := ∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

theorem recip_swapped : TendsTo' recip 0 := by
  obtain ⟨N, hN⟩ := exists_nat_gt (1 / ε)

end EpsilonNotYetChosen
