-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# SqrtTwo
Lesson 35-05's theorem used as a tool. Somewhere between `1` and `2` there is a number whose
square is `2`. You do not construct it: the intermediate value theorem promises it, once you
show that its hypotheses hold. The goal is an `∃`, the theorem's conclusion is a `⊆`. Can
`apply` match them, and what does it leave for you to prove?
-/
namespace SqrtTwo

/-- There is a real number in `[1, 2]` whose square is `2`. -/
theorem sqrt_two_exists : ∃ c ∈ Set.Icc (1 : ℝ) 2, c * c = 2 := by
  apply intermediate_value_Icc (by norm_num : (1 : ℝ) ≤ 2) -- @at s1
  · exact (continuous_id.mul continuous_id).continuousOn -- @at s2
  · constructor <;> norm_num -- @at s3

/-- The same proof, with the continuity slot discharged by `fun_prop`. -/
theorem sqrt_two_exists' : ∃ c ∈ Set.Icc (1 : ℝ) 2, c * c = 2 := by
  apply intermediate_value_Icc (by norm_num : (1 : ℝ) ≤ 2) -- @at p1
  · fun_prop -- @at p2
  · constructor <;> norm_num -- @at p3

end SqrtTwo
