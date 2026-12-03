-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# CubeResidues
Lesson 33-04's route through congruence classes: `6` divides `n ^ 3 - n` for every integer `n`.
First the claim about the six elements of `ZMod 6`; then the divisibility in `ℤ`, moved into
`ZMod 6` with a cast lemma. What is left to prove after the `apply` line, and after `push_cast`?
-/
namespace CubeResidues

/-- In `ZMod 6`, every cube minus the number is 0. -/
theorem cube_sub_zmod_six : ∀ x : ZMod 6, x ^ 3 - x = 0 := by
  decide -- @at c1

/-- `6` divides `n ^ 3 - n` for every integer `n`, by way of `ZMod 6`. -/
theorem six_dvd_cube_sub (n : ℤ) : (6 : ℤ) ∣ n ^ 3 - n := by
  apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 6).mp -- @at c2
  push_cast -- @at c3
  exact cube_sub_zmod_six n -- @at c4

end CubeResidues
