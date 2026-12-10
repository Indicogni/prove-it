-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linter.Lint

/-!
# DeprecatedNoSince
Lesson 46-02: the pair-sums lemma has shipped as `pairSums_ker_dim`, and a follow-up pull request
renames it. The old name is kept as a deprecated alias, but the attribute names no date. Who
complains: Lean, the linters, or both?
-/
namespace DeprecatedNoSince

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

/--
warning: `[deprecated]` attribute should specify the date or library version at which the deprecation was introduced, using `(since := "...")`
-/
#guard_msgs (substring := true) in
@[deprecated finrank_ker_pairSums]
theorem pairSums_ker_dim : finrank ℚ (LinearMap.ker pairSums) = 1 := finrank_ker_pairSums

/--
error: -- Found 1 error in 5 declarations (plus 4 automatically generated ones) in the current file with 1 linters

/- The `deprecatedNoSince` linter reports:
FOUND `deprecated` tags without `since` dates.
This linter can be disabled with `@[nolint deprecatedNoSince]`. -/
#check pairSums_ker_dim /- `deprecated` attribute without `since` date -/
-/
#guard_msgs (whitespace := lax) in
#lint only deprecatedNoSince

end DeprecatedNoSince
