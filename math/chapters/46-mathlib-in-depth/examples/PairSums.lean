-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases

/-!
# PairSums
Lesson 46-01, the math lens: the pair-sums map from `ℚ³` to `ℚ²`, built as a structure (a function
and two proofs). Which vectors does it send to zero? How many independent directions do they fill?
-/
namespace PairSums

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

/-- What the pair-sums map does to a vector, as an equation you can rewrite with. -/
theorem pairSums_apply (v : Fin 3 → ℚ) : pairSums v = ![v 0 + v 1, v 1 + v 2] := rfl

/-- Is the vector `(1, -1, 1)` sent to zero? -/
theorem alternating_mem_ker : ![(1 : ℚ), -1, 1] ∈ LinearMap.ker pairSums := by
  rw [LinearMap.mem_ker] -- @at k1
  ext i -- @at k2
  fin_cases i <;> simp [pairSums] -- @at k3

/-- Does every vector of `ℚ²` arise as the pair sums of some vector of `ℚ³`? -/
theorem pairSums_surjective : Function.Surjective pairSums := by
  intro w
  refine ⟨![w 0, 0, w 1], ?_⟩
  ext i
  fin_cases i <;> simp [pairSums_apply]

/-- How many independent directions does the kernel of the pair-sums map have? -/
theorem finrank_ker_pairSums : finrank ℚ (LinearMap.ker pairSums) = 1 := by
  have h := LinearMap.finrank_range_add_finrank_ker pairSums -- @at q1
  rw [LinearMap.range_eq_top.mpr pairSums_surjective, finrank_top, Module.finrank_fin_fun,
    Module.finrank_fin_fun] at h
  omega -- @at q3

end PairSums
