-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# EverywhereNotOn
Lesson 35-05's error. The intermediate value theorem asks for `ContinuousOn f (Set.Icc a b)`:
continuity on the interval. The proof below first proves, as `hc`, that the square function is
continuous everywhere, and then offers `hc`. Which statement did `hc` prove, and which one did the
theorem ask for?
-/
namespace EverywhereNotOn

theorem sq_hits_two : ∃ c ∈ Set.Icc (1 : ℝ) 2, c * c = 2 := by
  have hc : Continuous (fun x : ℝ => x * x) := continuous_id.mul continuous_id
  apply intermediate_value_Icc (by norm_num : (1 : ℝ) ≤ 2)
  · exact hc
  · constructor <;> norm_num

end EverywhereNotOn
