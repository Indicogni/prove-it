-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linter.Lint
/-!
# DiffsApi
Core item (math lens) for lesson 46-02: a contributor's small file about the differences of a
vector in `ℚ³`, `(x, y, z) ↦ (x - y, y - z)`. The kernel of that map is still to be proved, and a
reviewer will run Mathlib's declaration linters on everything here. What does the file still owe?
-/
namespace DiffsApi

open Module

-- >>> GAP s1 (core): the definition as the contributor wrote it; bring it to Mathlib's standard. -- @shipped
/-- The differences of neighbouring entries of a vector in `ℚ³`: `(x, y, z) ↦ (x - y, y - z)`,
a linear map to `ℚ²`. Its kernel is the line of constant vectors. -/
def diffs : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ) where
  toFun v := ![v 0 - v 1, v 1 - v 2]
  map_add' v w := by
    ext i
    fin_cases i <;> simp <;> ring
  map_smul' c v := by
    ext i
    fin_cases i <;> simp <;> ring
-- <<< GAP s1

-- >>> GAP helpers (optional): lemmas of your own, to the same standard as the rest of the file.
-- <<< GAP helpers

theorem diffs_apply (v : Fin 3 → ℚ) : diffs v = ![v 0 - v 1, v 1 - v 2] := rfl

theorem diffs_surjective : Function.Surjective diffs := by
  intro w
  refine ⟨![w 0 + w 1, w 1, 0], ?_⟩
  ext i
  fin_cases i <;> simp [diffs_apply]

theorem finrank_ker_diffs : finrank ℚ (LinearMap.ker diffs) = 1 := by
  -- >>> GAP g1 (core): the kernel of the difference map is a line.
  have h := LinearMap.finrank_range_add_finrank_ker diffs
  rw [LinearMap.range_eq_top.mpr diffs_surjective, finrank_top, Module.finrank_fin_fun,
    Module.finrank_fin_fun] at h
  omega
  -- <<< GAP g1

end DiffsApi
