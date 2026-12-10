-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.MinImports

/-!
# WhereItLives
Lessons 46-01 and 46-02: which Mathlib files does a statement need? `#min_imports in` names the
smallest set of modules a declaration uses, so it also tells you where a lemma lives in the
folder tree. Which file holds kernel membership? Which holds rank–nullity?
-/
namespace WhereItLives

open Module

/--
info: public import Mathlib.Algebra.Module.Pi
public import Mathlib.Algebra.Ring.Rat
public import Mathlib.Algebra.Module.Submodule.Ker
-/
#guard_msgs (whitespace := lax) in
#min_imports in
theorem kernel_membership (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) (v : Fin 3 → ℚ) :
    v ∈ LinearMap.ker f ↔ f v = 0 :=
  LinearMap.mem_ker

/-- info: public import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas -/
#guard_msgs (whitespace := lax) in
#min_imports in
theorem dimensions_add_up (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ)) :
    finrank ℚ (LinearMap.range f) + finrank ℚ (LinearMap.ker f) = finrank ℚ (Fin 3 → ℚ) :=
  LinearMap.finrank_range_add_finrank_ker f

end WhereItLives
