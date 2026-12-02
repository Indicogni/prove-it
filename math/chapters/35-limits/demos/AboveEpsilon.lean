-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# AboveEpsilon
Lesson 35-01's read-the-state item. A teammate proved that the reciprocal sequence tends to `0`
with the moves of the worked proof, changed one number, and could not finish: the proof stops at
a `sorry`. Read the state at each anchor. Which step put the wrong number into the proof, and at
which index does the last goal fail?
-/
namespace AboveEpsilon

/-- `TendsTo a L`, read "a tends to L": for every tolerance `ε > 0` there is a threshold `N` such
that every term from index `N` on is within `ε` of `L`. -/
def TendsTo (a : ℕ → ℝ) (L : ℝ) : Prop := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε

/-- The reciprocal sequence `1, 1/2, 1/3, …`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

theorem recip_tendsTo_zero : TendsTo recip 0 := by
  intro ε hε -- @at a1
  obtain ⟨N, hN⟩ := exists_nat_gt ε -- @at a2
  use N -- @at a3
  intro n hn -- @at a4
  have hn' : (N : ℝ) ≤ n := by exact_mod_cast hn -- @at a5
  rw [recip, sub_zero, abs_of_pos (by positivity)] -- @at a6
  rw [one_div_lt (by positivity) hε] -- @at a7
  sorry

end AboveEpsilon
