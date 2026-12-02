-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# LineContinuous
Warm-up for lesson 35-05. The line `t ↦ 3 * t + 1` is continuous at every point `x`. Prove it from
the chapter's definition `ContAt`. A tolerance `ε` arrives; which window `δ` keeps the values
within `ε`, and does your window depend on the point `x`?
-/
namespace LineContinuous

/-- `ContAt f x`, read "f is continuous at x": for every tolerance `ε > 0` there is a window
`δ > 0` such that every point `y` within `δ` of `x` has its value `f y` within `ε` of `f x`. -/
def ContAt (f : ℝ → ℝ) (x : ℝ) : Prop :=
  ∀ ε > 0, ∃ δ > 0, ∀ y, |y - x| < δ → |f y - f x| < ε

/-- The line `t ↦ 3 * t + 1` is continuous at every point `x`. -/
theorem line_contAt (x : ℝ) : ContAt (fun t => 3 * t + 1) x := by
  -- >>> GAP g1 (warm-up): take ε, answer with a window δ > 0, then bound the distance of values.
  intro ε hε
  use ε / 3
  constructor
  · positivity
  · intro y hy
    change abs (3 * y + 1 - (3 * x + 1)) < ε
    have e : 3 * y + 1 - (3 * x + 1) = 3 * (y - x) := by ring
    rw [e, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)]
    linarith
  -- <<< GAP g1

end LineContinuous
