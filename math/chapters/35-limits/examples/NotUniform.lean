-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Topology.Order.MonotoneConvergence
/-!
# NotUniform
Lesson 35-05's second worked proof. Uniform continuity moves the point after the window: one `δ`
must serve every point at once. The square function is continuous at every point. Is it
uniformly continuous? To refute the claim, you must answer a window `δ` that someone else chose
with two points it fails on. Where on the line do you look for them?
-/
namespace NotUniform

/-- `UnifCont f`, read "f is uniformly continuous": for every tolerance `ε > 0` there is one
window `δ > 0` that works at every point `x` at once. It models the textbook definition on all of
`ℝ`; compare `ContAt` in `examples/ContinuityByHand.lean`, where the point comes first. -/
def UnifCont (f : ℝ → ℝ) : Prop :=
  ∀ ε > 0, ∃ δ > 0, ∀ x y, |y - x| < δ → |f y - f x| < ε

/-- The square function is not uniformly continuous on `ℝ`. -/
theorem sq_not_unifCont : ¬ UnifCont (fun x => x * x) := by
  intro h -- @at n1
  obtain ⟨δ, hδ, hδx⟩ := h 1 one_pos -- @at n2
  have hxy : abs (1 / δ + δ / 2 - 1 / δ) < δ := by -- @at n3
    rw [add_sub_cancel_left, abs_of_pos (by positivity)]
    linarith
  have hy := hδx (1 / δ) (1 / δ + δ / 2) hxy -- @at n4
  have e : (1 / δ + δ / 2) * (1 / δ + δ / 2) - 1 / δ * (1 / δ) = 1 + δ * δ / 4 := by -- @at n5
    field_simp
    ring
  change abs ((1 / δ + δ / 2) * (1 / δ + δ / 2) - 1 / δ * (1 / δ)) < 1 at hy -- @at n6
  rw [e, abs_of_pos (by positivity)] at hy -- @at n7
  have hpos : 0 < δ * δ / 4 := by positivity -- @at n8
  linarith -- @at n9

end NotUniform
