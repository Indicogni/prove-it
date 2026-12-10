-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# NoInjection
Lesson 46-01, the Proof Theater model: the chapter's hook theorem, one tactic per line. Can a
linear map from three-dimensional rational space to two-dimensional rational space be one-to-one?
Before each step, say what the new hypothesis will state, and which numbers `omega` sees at the end.
-/
namespace NoInjection

open Module

/-- Can a linear map from `ℚ³` to `ℚ²` send different vectors to different vectors? -/
theorem no_injection (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) : ¬ Function.Injective f := by
  intro hf -- @at s1
  have h1 := LinearMap.finrank_range_add_finrank_ker f -- @at s2
  have h2 := Submodule.finrank_le (LinearMap.range f) -- @at s3
  rw [LinearMap.ker_eq_bot.mpr hf] at h1 -- @at s4
  rw [finrank_bot] at h1 -- @at s5
  rw [Module.finrank_fin_fun] at h1 -- @at s6
  rw [Module.finrank_fin_fun] at h2 -- @at s7
  omega -- @at s8

end NoInjection
