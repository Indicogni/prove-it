-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# SquareNotUniform
Lesson 06-05, `:::from-math` live link (optional, ungraded). The square function on ℝ is not
uniformly continuous. `square_not_uniform` states the negation of uniform continuity with its
quantifiers written out, in the shape the negation rule of lesson 06-06 gives: there is an
`ε > 0` (here `ε = 1`) such that for every `δ > 0` some `x` and `y` are closer than `δ` while
their squares are at least `1` apart. The witnesses are `x = 1/δ` and `y = x + δ/2`, chosen after
`δ`, so they may depend on it. `not_uniformContinuous_sq` restates the same fact with Mathlib's
own definition, `UniformContinuous`, through `Metric.uniformContinuous_iff`.
-/
namespace SquareNotUniform

/-- For `ε = 1`, every `δ > 0` has two points closer than `δ` whose squares are `1` or more
apart: `y² − x² = δ·x + δ²/4` with `x = 1/δ` and `y = x + δ/2`. -/
theorem square_not_uniform :
    ∃ ε > 0, ∀ δ > 0, ∃ x y : ℝ, |y - x| < δ ∧ ε ≤ |y ^ 2 - x ^ 2| := by
  refine ⟨1, one_pos, fun δ hδ => ⟨1 / δ, 1 / δ + δ / 2, ?_, ?_⟩⟩
  · rw [add_sub_cancel_left, abs_of_pos (by positivity)]
    linarith
  · have expand : (1 / δ + δ / 2) ^ 2 - (1 / δ) ^ 2 = 1 + δ ^ 2 / 4 := by
      field_simp
      ring
    rw [expand, abs_of_pos (by positivity)]
    linarith [sq_nonneg δ]

/-- The same fact with Mathlib's definition of uniform continuity. -/
theorem not_uniformContinuous_sq : ¬ UniformContinuous (fun x : ℝ => x ^ 2) := by
  intro hu
  obtain ⟨ε, hε, hfar⟩ := square_not_uniform
  obtain ⟨δ, hδ, hclose⟩ := Metric.uniformContinuous_iff.mp hu ε hε
  obtain ⟨x, y, hxy, hsq⟩ := hfar δ hδ
  have h := @hclose y x (by rw [Real.dist_eq]; exact hxy)
  rw [Real.dist_eq] at h
  exact absurd hsq (not_le.mpr h)

end SquareNotUniform
