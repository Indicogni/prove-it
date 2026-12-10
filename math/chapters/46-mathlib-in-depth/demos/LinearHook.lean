-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# LinearHook
The chapter 46 hook: every linear map from three-dimensional rational space to two-dimensional
rational space sends some nonzero vector to zero, so none of them is injective. The proof is five
lines long and re-proves nothing: it looks up rank–nullity and three lemmas around it. Read-only,
because linear-map notation is taught in lesson 46-01. Shown in the chapter README only.
-/
namespace LinearHook

open Module

theorem no_injection (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) : ¬ Function.Injective f := by
  intro hf
  have h1 := LinearMap.finrank_range_add_finrank_ker f
  have h2 := Submodule.finrank_le (LinearMap.range f)
  rw [LinearMap.ker_eq_bot.mpr hf, finrank_bot, Module.finrank_fin_fun] at h1
  rw [Module.finrank_fin_fun] at h2
  omega

end LinearHook
