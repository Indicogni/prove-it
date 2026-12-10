-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace NullityApi.Hidden
open NullityApi Module

-- Downstream check: a file written before the rename still compiles with the old name, Lean
-- tells its author which name replaces it, and the old name still means the nullity.
-- @lesson 46-02
/--
warning: `NullityApi.kerDim` has been deprecated: Use `NullityApi.nullity` instead
-/
#guard_msgs (substring := true) in
theorem downstream_old {K V W : Type*} [DivisionRing K] [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W] (f : V →ₗ[K] W) :
    NullityApi.kerDim f = finrank K (LinearMap.ker f) :=
  rfl

/-- Witness: the hypothesis of `nullity_pos_of_finrank_lt` can hold. The zero map from `ℚ³` to
`ℚ²`, where `2 < 3`. -/
-- @lesson 46-01
theorem witness_pos : 0 < nullity (0 : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) :=
  nullity_pos_of_finrank_lt 0 (by simp only [Module.finrank_fin_fun]; omega)

/-- `nullity_zero` at a concrete space: the zero map on `ℚ³` has nullity 3. -/
-- @lesson 46-01
theorem nullity_zero_three : nullity (0 : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) = 3 := by
  rw [nullity_zero, Module.finrank_fin_fun]

-- Mathlib's declaration linters, on the whole file: docstrings on definitions, names, deprecation
-- dates, unused arguments and the rest of the default set.
-- @lesson 46-02
#lint

end NullityApi.Hidden
