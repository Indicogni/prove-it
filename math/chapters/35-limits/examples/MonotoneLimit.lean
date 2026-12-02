-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# MonotoneLimit
Lesson 35-05's second tool. Mathlib proves that a sequence which never goes down and stays below
some bound tends to its least upper bound. Here the tool meets the climbing sequence
`0, 1/2, 2/3, …`. What does `apply` ask you to show before it hands over the limit?
-/
namespace MonotoneLimit

/-- The climbing sequence `0, 1/2, 2/3, …`: the term with index `n` is `1 - 1 / (n + 1)`, in `ℝ`. -/
noncomputable def climb (n : ℕ) : ℝ := 1 - 1 / ((n : ℝ) + 1)

/-- The climbing sequence never goes down. -/
theorem climb_mono : Monotone climb := by
  intro m n hmn -- @at m1
  have h : (m : ℝ) ≤ n := by exact_mod_cast hmn -- @at m2
  rw [climb, climb] -- @at m3
  gcongr -- @at m4

/-- The reciprocal sequence `1, 1/2, 1/3, …`. -/
noncomputable def recip (n : ℕ) : ℝ := 1 / ((n : ℝ) + 1)

/-- The reciprocal sequence is bounded above, by 1: one number at least every value. -/
theorem recip_bdd : BddAbove (Set.range recip) := by
  refine ⟨1, ?_⟩ -- @at b1
  rintro _ ⟨n, rfl⟩ -- @at b2
  rw [recip, div_le_one (by positivity)] -- @at b3
  have h : (0 : ℝ) ≤ n := by positivity -- @at b4
  linarith -- @at b5

open Filter

/-- If the climbing sequence is bounded above, it tends to its least upper bound. -/
theorem climb_tendsto_sup (hbdd : BddAbove (Set.range climb)) :
    Tendsto climb atTop (nhds (⨆ n, climb n)) := by
  apply tendsto_atTop_ciSup -- @at t1
  · exact climb_mono -- @at t2
  · exact hbdd -- @at t3

end MonotoneLimit
