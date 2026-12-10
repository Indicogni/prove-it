-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# RankNullityNeedsFinite
Lesson 46-01: rank–nullity stated the way a textbook writes its formula, for a linear map from
`V` to `W` over a field `K`, with Mathlib's lemma as the proof. What does Lean say? And what does
it say about the second statement, which differs from the first in one argument?
-/
namespace RankNullityNeedsFinite

open Module

theorem rank_nullity_anywhere {K V W : Type*} [Field K] [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W] (f : V →ₗ[K] W) :
    finrank K (LinearMap.range f) + finrank K (LinearMap.ker f) = finrank K V :=
  LinearMap.finrank_range_add_finrank_ker f

theorem rank_nullity_finite {K V W : Type*} [Field K] [AddCommGroup V] [Module K V]
    [FiniteDimensional K V] [AddCommGroup W] [Module K W] (f : V →ₗ[K] W) :
    finrank K (LinearMap.range f) + finrank K (LinearMap.ker f) = finrank K V :=
  LinearMap.finrank_range_add_finrank_ker f

end RankNullityNeedsFinite
