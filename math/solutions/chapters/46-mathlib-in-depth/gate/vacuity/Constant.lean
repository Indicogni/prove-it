-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 46-gate`): with `nullity f := default`, every map has
-- nullity 0, so the locked `nullity_zero` is false: the zero map on `ℚ¹` has a one-dimensional
-- kernel.
theorem NullityApi.refute_nullity_zero :
    ¬ NullityApi.nullity (0 : (Fin 1 → ℚ) →ₗ[ℚ] (Fin 1 → ℚ)) = Module.finrank ℚ (Fin 1 → ℚ) := by
  rw [Module.finrank_fin_fun]
  intro h
  exact absurd h (by unfold NullityApi.nullity; decide)

-- Second refutation: with `nullity f := default`, the locked `nullity_pos_of_finrank_lt` is false
-- at the zero map from `ℚ²` to `ℚ¹`, where `1 < 2` holds and the nullity would have to be positive.
theorem NullityApi.refute_nullity_pos :
    ¬ 0 < NullityApi.nullity (0 : (Fin 2 → ℚ) →ₗ[ℚ] (Fin 1 → ℚ)) := by
  unfold NullityApi.nullity
  decide

-- With `kerDim f := default`, the old name no longer means the nullity: the hidden downstream
-- check `kerDim f = finrank K (LinearMap.ker f)` fails at the zero map on `ℚ¹`.
theorem NullityApi.refute_kerDim :
    ¬ NullityApi.kerDim (0 : (Fin 1 → ℚ) →ₗ[ℚ] (Fin 1 → ℚ)) =
      Module.finrank ℚ (LinearMap.ker (0 : (Fin 1 → ℚ) →ₗ[ℚ] (Fin 1 → ℚ))) := by
  unfold NullityApi.kerDim
  rw [LinearMap.ker_zero, finrank_top, Module.finrank_fin_fun]
  decide
