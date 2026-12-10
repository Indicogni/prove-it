-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linter.Lint

/-!
# PairSumsContribution

Lesson 46-02: the pair-sums contribution after review. This header is its module docstring, in
the shape Mathlib's documentation style asks for: a title, a summary, then the main definitions and
results.

## Main definitions

* `PairSumsContribution.pairSums`: the pair sums `(x, y, z) ↦ (x + y, y + z)`, a linear map
  from `ℚ³` to `ℚ²`.

## Main results

* `PairSumsContribution.pairSums_surjective`: every vector of `ℚ²` is the pair sums of a vector.
* `PairSumsContribution.finrank_ker_pairSums`: the kernel of the pair-sums map is a line.

## Tags

linear map, kernel, rank–nullity
-/
namespace PairSumsContribution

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

/-- The kernel of the pair-sums map is a line: rank–nullity, with a range that is all of `ℚ²`. -/
theorem finrank_ker_pairSums : finrank ℚ (LinearMap.ker pairSums) = 1 := by
  have h := LinearMap.finrank_range_add_finrank_ker pairSums -- @at r1
  rw [LinearMap.range_eq_top.mpr pairSums_surjective, finrank_top, Module.finrank_fin_fun,
    Module.finrank_fin_fun] at h
  omega -- @at r3

/--
info: -- Found 0 errors in 4 declarations (plus 4 automatically generated ones) in the current file with 15 linters


-- All linting checks passed!
-/
#guard_msgs (whitespace := lax) in
#lint

end PairSumsContribution
