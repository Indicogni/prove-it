-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# Bisection
Lesson 35-05's code lens. Bisection looks for a root of `x * x * x - x - 1` in `[1, 2]`: it halves
the interval and keeps the half where the sign changes. The first part runs a few halvings in
the rationals `ℚ`. The second part proves, over `ℝ`, that there is a root to find. Which of the
two tells you that the shrinking intervals close in on something?
-/
namespace Bisection

/-- The cubic in `ℚ`, so that `#eval` can compute it. -/
def cubicQ (x : ℚ) : ℚ := x * x * x - x - 1

/-- One bisection step on the interval `(lo, hi)` for `g`: compute the midpoint and keep the half
on which `g` changes sign (or hits `0`). It models the textbook algorithm in exact rationals; it
is not a floating-point implementation. -/
def step (g : ℚ → ℚ) (p : ℚ × ℚ) : ℚ × ℚ :=
  if g p.1 * g ((p.1 + p.2) / 2) ≤ 0 then (p.1, (p.1 + p.2) / 2) else ((p.1 + p.2) / 2, p.2)

#eval [cubicQ 1, cubicQ 2] -- @at ends
#eval (List.range 7).map (fun k => Nat.iterate (step cubicQ) k (1, 2)) -- @at halvings

/-- The cubic `x * x * x - x - 1` has a root in `[1, 2]`. -/
theorem cubic_root_exists : ∃ c ∈ Set.Icc (1 : ℝ) 2, c * c * c - c - 1 = 0 := by
  have hab : (1 : ℝ) ≤ 2 := by norm_num
  apply intermediate_value_Icc hab -- @at r1
  · exact ((((continuous_id.mul continuous_id).mul continuous_id).sub continuous_id).sub
      continuous_const).continuousOn -- @at r2
  · constructor -- @at r3
    · norm_num -- @at r4
    · norm_num -- @at r5

end Bisection
