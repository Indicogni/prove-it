-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Defs
import Mathlib.RingTheory.Polynomial.Basic

/-!
# JunkFinrank
Lesson 46-01: `Module.finrank` returns a natural number for every vector space, finite or not.
What number does it give a space with no finite basis, such as the polynomials in one variable
over `ℚ`? And which lemma states the convention for every such space?
-/
namespace JunkFinrank

open Polynomial

/--
info: @Module.finrank_of_infinite_dimensional : ∀ {K : Type u_1} {V : Type u_2} [inst : DivisionRing K]
  [inst_1 : AddCommGroup V] [inst_2 : Module K V], ¬FiniteDimensional K V → Module.finrank K V = 0
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_of_infinite_dimensional

/--
info: @Polynomial.not_finite : ∀ {R : Type u_1} [inst : Semiring R] [Nontrivial R], ¬Module.Finite R R[X]
-/
#guard_msgs (whitespace := lax) in
#check @Polynomial.not_finite

example : Module.finrank ℚ ℚ[X] = 0 :=
  Module.finrank_of_infinite_dimensional Polynomial.not_finite

end JunkFinrank
