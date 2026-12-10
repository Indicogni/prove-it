-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases

/-!
# DeprecatedWrongTarget
Lesson 46-02: a deprecated alias whose attribute points at the wrong lemma: the old name
`pairSums_ker_dim` is about the kernel's dimension, and the attribute names
`pairSums_surjective` as its replacement. Lean accepts the file. Does it say anything?
-/
namespace DeprecatedWrongTarget

open Module

/-- The pair sums of a vector in `ℚ³`: `(x, y, z) ↦ (x + y, y + z)`, a linear map to `ℚ²`. -/
def pairSums : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ) where
  toFun v := ![v 0 + v 1, v 1 + v 2]
  map_add' v w := by
    ext i
    fin_cases i <;> simp <;> ring
  map_smul' c v := by
    ext i
    fin_cases i <;> simp <;> ring

theorem pairSums_apply (v : Fin 3 → ℚ) : pairSums v = ![v 0 + v 1, v 1 + v 2] := rfl

theorem pairSums_surjective : Function.Surjective pairSums := by
  intro w
  refine ⟨![w 0, 0, w 1], ?_⟩
  ext i
  fin_cases i <;> simp [pairSums_apply]

theorem finrank_ker_pairSums : finrank ℚ (LinearMap.ker pairSums) = 1 := by
  have h := LinearMap.finrank_range_add_finrank_ker pairSums
  rw [LinearMap.range_eq_top.mpr pairSums_surjective, finrank_top, Module.finrank_fin_fun,
    Module.finrank_fin_fun] at h
  omega

/--
warning: The updated constant has a different type:
  Function.Surjective ⇑pairSums
instead of
  finrank ℚ ↥pairSums.ker = 1

This suggests that addressing the deprecation might be more involved than simply replacing the old name with the new name. This is often expected, but sometimes it indicates that the deprecation is in favor of the wrong declaration, or that there is a mistake in one of the statements.

If the type difference is intentional, use `+typeChanged` to silence this warning.

Hint: Add `+typeChanged`:
  [apply] +typeChanged
-/
#guard_msgs (whitespace := lax) in
@[deprecated pairSums_surjective (since := "2026-12-08")]
theorem pairSums_ker_dim : finrank ℚ (LinearMap.ker pairSums) = 1 := finrank_ker_pairSums

end DeprecatedWrongTarget
