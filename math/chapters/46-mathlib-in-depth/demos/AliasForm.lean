-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases

/-!
# AliasForm
Lesson 46-02: the form Mathlib's own files use for a renamed lemma or definition, the `alias`
command with a `deprecated` attribute. It does the same job as the theorem and definition forms the
course's exercises use. Does `#lint` ask for a docstring on an aliased definition?
Read-only: the course's graded files write the theorem and definition forms.
-/
namespace AliasForm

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

theorem finrank_ker_pairSums : finrank ℚ (LinearMap.ker pairSums) = 1 := by
  have h := LinearMap.finrank_range_add_finrank_ker pairSums
  rw [LinearMap.range_eq_top.mpr pairSums_surjective, finrank_top, Module.finrank_fin_fun,
    Module.finrank_fin_fun] at h
  omega

@[deprecated (since := "2026-12-08")] alias pairSums_ker_dim := finrank_ker_pairSums

-- A downstream file, written before the rename:
/--
warning: `AliasForm.pairSums_ker_dim` has been deprecated: Use `AliasForm.finrank_ker_pairSums` instead

Hint: Replace the deprecated name:
  f̲i̲n̲r̲a̲n̲k̲_̲k̲e̲r̲_̲pairSums_̵k̵e̵r̵_̵d̵i̵m̵
-/
#guard_msgs (whitespace := lax) in
theorem kernel_is_a_line : finrank ℚ (LinearMap.ker pairSums) = 1 := pairSums_ker_dim

-- A renamed definition, in the same form: the old name of the map, with no docstring written.
@[deprecated (since := "2026-12-08")] alias pairSumsMap := pairSums

/--
info: -- Found 0 errors in 7 declarations (plus 4 automatically generated ones) in the current file with 15 linters


-- All linting checks passed!
-/
#guard_msgs (whitespace := lax) in
#lint

end AliasForm
