-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# RewriteOrder
Lesson 46-01, IN YOUR EDITOR: the hook theorem with the line `rw [LinearMap.ker_eq_bot.mpr hf] at h1`
deleted. `finrank_bot` rewrites the dimension of `⊥`. Is there a `⊥` in `h1` yet?
-/
namespace RewriteOrder

open Module

theorem no_injection (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) : ¬ Function.Injective f := by
  intro hf
  have h1 := LinearMap.finrank_range_add_finrank_ker f
  have h2 := Submodule.finrank_le (LinearMap.range f)
  rw [finrank_bot] at h1
  rw [Module.finrank_fin_fun] at h1
  rw [Module.finrank_fin_fun] at h2
  omega

end RewriteOrder
