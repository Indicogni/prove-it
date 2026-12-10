-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# NoSurjection
Core exercise for lesson 46-01. Pairs of rationals form a space of dimension 2, triples a space of
dimension 3. Can a linear map from pairs reach every triple? This exercise writes the spaces as
products, `ℚ × ℚ` and `ℚ × ℚ × ℚ`, not as `Fin n → ℚ`, so the lemma that gives their dimension is
one lesson 46-01 did not show.
-/
namespace NoSurjection

/-- No linear map from `ℚ × ℚ` to `ℚ × ℚ × ℚ` is onto. -/
theorem no_surjection (f : ℚ × ℚ →ₗ[ℚ] ℚ × ℚ × ℚ) : ¬ Function.Surjective f := by
  -- >>> GAP g1 (core): count dimensions, as `no_injection` does; the dimension of a product is new.
  intro hs
  have h := LinearMap.finrank_range_add_finrank_ker f
  rw [LinearMap.range_eq_top.mpr hs, finrank_top] at h
  simp only [Module.finrank_prod, Module.finrank_self] at h
  omega
  -- <<< GAP g1

end NoSurjection
