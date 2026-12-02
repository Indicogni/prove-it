-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# ContinuityByHand
Lesson 35-05's first worked proof. You write the ε–δ definition of continuity at a point yourself,
then prove from it that the square function is continuous at `1`. A tolerance `ε` arrives first;
you answer with a window `δ`. How small must the window be, and why does the answer use `min`?
-/
namespace ContinuityByHand

/-- `ContAt f x`, read "f is continuous at x": for every tolerance `ε > 0` there is a window
`δ > 0` such that every point `y` within `δ` of `x` has its value `f y` within `ε` of `f x`. It
models the textbook ε–δ definition for functions from `ℝ` to `ℝ`, at one point. -/
def ContAt (f : ℝ → ℝ) (x : ℝ) : Prop :=
  ∀ ε > 0, ∃ δ > 0, ∀ y, |y - x| < δ → |f y - f x| < ε

/-- The square function is continuous at `1`. -/
theorem sq_contAt_one : ContAt (fun x => x * x) 1 := by
  intro ε hε -- @at c1
  use min 1 (ε / 3) -- @at c2
  constructor -- @at c3
  · positivity -- @at c4
  · intro y hy -- @at c5
    have h1 : abs (y - 1) < 1 := lt_of_lt_of_le hy (min_le_left 1 (ε / 3)) -- @at c6
    have h2 : abs (y - 1) < ε / 3 := lt_of_lt_of_le hy (min_le_right 1 (ε / 3)) -- @at c7
    have h3 : abs (y + 1) < 3 := by -- @at c8
      rw [abs_lt] at h1 ⊢
      constructor <;> linarith [h1.1, h1.2]
    change abs (y * y - 1 * 1) < ε -- @at c9
    have e : y * y - 1 * 1 = (y - 1) * (y + 1) := by ring -- @at c10
    rw [e, abs_mul] -- @at c11
    calc abs (y - 1) * abs (y + 1) ≤ ε / 3 * abs (y + 1) := by gcongr -- @at c12
      _ < ε / 3 * 3 := by gcongr
      _ = ε := by ring

end ContinuityByHand
