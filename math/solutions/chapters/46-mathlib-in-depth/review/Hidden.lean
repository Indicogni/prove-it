-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SurjectionApi.Hidden
open SurjectionApi Module

/-- Witness: the hypotheses of `finrank_ker_of_surjective` can hold. The first coordinate of a
vector in `ℚ²` is a surjective linear map to `ℚ`, and its kernel is a line. -/
-- @lesson 46-01
theorem proj_witness :
    finrank ℚ (LinearMap.ker (LinearMap.proj 0 : (Fin 2 → ℚ) →ₗ[ℚ] ℚ)) = 1 :=
  (finrank_ker_of_surjective (LinearMap.proj 0 : (Fin 2 → ℚ) →ₗ[ℚ] ℚ)
    (fun c => ⟨fun _ => c, rfl⟩)).trans (by rw [Module.finrank_fin_fun, Module.finrank_self])

end SurjectionApi.Hidden
