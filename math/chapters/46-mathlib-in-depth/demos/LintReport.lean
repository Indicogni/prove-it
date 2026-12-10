-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linter.Lint

/-!
# LintReport
Lesson 46-02: a first draft of a contribution about the pair-sums map `(x, y, z) ↦ (x + y, y + z)`.
Every proof in it is complete and Lean accepts the file, with one warning. Is it ready for
review? `#lint` runs Mathlib's declaration linters on this file.
Which declarations does it name, and for what?
-/
namespace LintReport

open Module

def pair_sums : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ) where
  toFun v := ![v 0 + v 1, v 1 + v 2]
  map_add' v w := by
    ext i
    fin_cases i <;> simp <;> ring
  map_smul' c v := by
    ext i
    fin_cases i <;> simp <;> ring

theorem pair_sums_apply (v : Fin 3 → ℚ) : pair_sums v = ![v 0 + v 1, v 1 + v 2] := rfl

/--
warning: There exists a global instance of type class `FiniteDimensional ℚ (Fin 3 → ℚ)`.
Please rely on this instance and remove the `[FiniteDimensional ℚ (Fin 3 → ℚ)]` assumption.

Note: This linter can be disabled with `set_option linter.concreteInstances false`
-/
#guard_msgs (whitespace := lax) in
theorem pair_sums_surjective [FiniteDimensional ℚ (Fin 3 → ℚ)] :
    Function.Surjective pair_sums := by
  intro w
  refine ⟨![w 0, 0, w 1], ?_⟩
  ext i
  fin_cases i <;> simp [pair_sums_apply]

theorem finrank_ker_pair_sums : finrank ℚ (LinearMap.ker pair_sums) = 1 := by
  have h := LinearMap.finrank_range_add_finrank_ker pair_sums
  rw [LinearMap.range_eq_top.mpr pair_sums_surjective, finrank_top, Module.finrank_fin_fun,
    Module.finrank_fin_fun] at h
  omega

/--
error: -- Found 3 errors in 4 declarations (plus 4 automatically generated ones) in the current file with 15 linters

/- The `defsWithUnderscore` linter reports:
FOUND definitions with an underscore in their name.
This linter can be disabled with `@[nolint defsWithUnderscore]`. -/
#check pair_sums /- The definition `LintReport.pair_sums` contains an underscore. This almost surely violates mathlib's naming convention; use lowerCamelCase or UpperCamelCase instead. -/

/- The `docBlame` linter reports:
DEFINITIONS ARE MISSING DOCUMENTATION STRINGS:
This linter can be disabled with `@[nolint docBlame]`. -/
#check pair_sums /- definition missing documentation string -/

/- The `unusedArguments` linter reports:
UNUSED ARGUMENTS.
This linter can be disabled with `@[nolint unusedArguments]`. -/
#check @pair_sums_surjective /- 1 unused argument:
  argument 1: [FiniteDimensional ℚ (Fin 3 → ℚ)] -/
-/
#guard_msgs (whitespace := lax) in
#lint

end LintReport
