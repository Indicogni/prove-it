-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases

/-!
# DeprecatedAlias
Lesson 46-02: the pair-sums file renames the lemma `pairSums_ker_dim` to `finrank_ker_pairSums`,
the name the naming convention gives its statement, and keeps the old name as a deprecated
alias. A downstream file written before the rename still says `pairSums_ker_dim`. Does it
still compile, and what does Lean tell its author?
-/
namespace DeprecatedAlias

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

@[deprecated finrank_ker_pairSums (since := "2026-12-08")]
theorem pairSums_ker_dim : finrank ℚ (LinearMap.ker pairSums) = 1 := finrank_ker_pairSums

-- A downstream file, written before the rename:
/--
warning: `DeprecatedAlias.pairSums_ker_dim` has been deprecated: Use `DeprecatedAlias.finrank_ker_pairSums` instead

Hint: Replace the deprecated name:
  f̲i̲n̲r̲a̲n̲k̲_̲k̲e̲r̲_̲pairSums_̵k̵e̵r̵_̵d̵i̵m̵
-/
#guard_msgs (whitespace := lax) in
theorem kernel_is_a_line : finrank ℚ (LinearMap.ker pairSums) = 1 := pairSums_ker_dim

end DeprecatedAlias
