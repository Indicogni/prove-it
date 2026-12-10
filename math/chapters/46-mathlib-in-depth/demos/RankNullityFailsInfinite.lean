-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.RingTheory.Polynomial.Basic

/-!
# RankNullityFailsInfinite
Lesson 46-01: rank–nullity without its finiteness hypothesis. The polynomials in one variable over
`ℚ` have no finite basis, so `finrank` gives them 0. Take the map that keeps a polynomial's
constant term. Do the dimensions of its range and its kernel still add up to the dimension of the
source?
-/
namespace RankNullityFailsInfinite

/--
info: @Polynomial.lcoeff_apply : ∀ {R : Type u_1} [inst : Semiring R] (n : ℕ) (f : Polynomial R),
  (Polynomial.lcoeff R n) f = f.coeff n
-/
#guard_msgs (whitespace := lax) in
#check @Polynomial.lcoeff_apply

open Module Polynomial

/-- The constant term of a polynomial, the coefficient of `x ^ 0`, as a linear map to `ℚ`. -/
noncomputable def constantTerm : ℚ[X] →ₗ[ℚ] ℚ := Polynomial.lcoeff ℚ 0

/-- Every rational number is the constant term of some polynomial. -/
theorem constantTerm_surjective : Function.Surjective constantTerm := by
  intro a
  exact ⟨Polynomial.C a, by simp [constantTerm]⟩

/-- Range plus kernel, against the source, when the source is not finite-dimensional. -/
theorem dimensions_do_not_add_up :
    finrank ℚ (LinearMap.range constantTerm) + finrank ℚ (LinearMap.ker constantTerm) ≠
      finrank ℚ ℚ[X] := by
  rw [LinearMap.range_eq_top.mpr constantTerm_surjective, finrank_top, Module.finrank_self,
    Module.finrank_of_infinite_dimensional Polynomial.not_finite]
  omega

end RankNullityFailsInfinite
