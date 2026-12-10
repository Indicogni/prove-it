-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# BridgeCards
Lesson 46-01, the bridge layer: lemmas that connect the area's definitions to things you already
have (injective and surjective functions, numbers), and the area's main theorem used as a tool.
Which hypotheses does rank–nullity ask for? Has a consequence you need already been proved?
-/
namespace BridgeCards

/--
info: @LinearMap.ker_eq_bot : ∀ {R : Type u_1} {R₂ : Type u_2} {M : Type u_3} {M₂ : Type u_4} [inst : Ring R]
  [inst_1 : Ring R₂] [inst_2 : AddCommGroup M] [inst_3 : AddCommGroup M₂] [inst_4 : Module R M] [inst_5 : Module R₂ M₂]
  {τ₁₂ : R →+* R₂} {f : M →ₛₗ[τ₁₂] M₂}, f.ker = ⊥ ↔ Function.Injective ⇑f
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.ker_eq_bot

/--
info: @LinearMap.range_eq_top : ∀ {R : Type u_1} {R₂ : Type u_2} {M : Type u_3} {M₂ : Type u_4} [inst : Semiring R]
  [inst_1 : Semiring R₂] [inst_2 : AddCommMonoid M] [inst_3 : AddCommMonoid M₂] [inst_4 : Module R M]
  [inst_5 : Module R₂ M₂] {τ₁₂ : R →+* R₂} [inst_6 : RingHomSurjective τ₁₂] {f : M →ₛₗ[τ₁₂] M₂},
  f.range = ⊤ ↔ Function.Surjective ⇑f
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.range_eq_top

/--
info: Module.finrank_fin_fun : ∀ (R : Type u_1) [inst : Semiring R] [StrongRankCondition R] {n : ℕ},
  Module.finrank R (Fin n → R) = n
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_fin_fun

/--
info: Module.finrank_self : ∀ (R : Type u_1) [inst : Semiring R] [StrongRankCondition R], Module.finrank R R = 1
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_self

/--
info: @LinearMap.finrank_range_add_finrank_ker : ∀ {K : Type u_1} {V : Type u_2} [inst : Ring K] [HasRankNullity.{u_2, u_1} K]
  [StrongRankCondition K] [inst_3 : AddCommGroup V] [inst_4 : Module K V] {V₂ : Type u_3} [inst_5 : AddCommGroup V₂]
  [inst_6 : Module K V₂] [Module.Finite K V] (f : V →ₗ[K] V₂),
  Module.finrank K ↥f.range + Module.finrank K ↥f.ker = Module.finrank K V
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.finrank_range_add_finrank_ker

/--
info: @LinearMap.ker_ne_bot_of_finrank_lt : ∀ {K : Type u_1} {V : Type u_2} [inst : DivisionRing K] [inst_1 : AddCommGroup V]
  [inst_2 : Module K V] {V₂ : Type u_3} [inst_3 : AddCommGroup V₂] [inst_4 : Module K V₂] [FiniteDimensional K V]
  [FiniteDimensional K V₂] {f : V →ₗ[K] V₂}, Module.finrank K V₂ < Module.finrank K V → f.ker ≠ ⊥
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.ker_ne_bot_of_finrank_lt

/--
info: @LinearMap.finrank_le_finrank_of_injective : ∀ {R : Type u_1} {M : Type u_2} [inst : Semiring R]
  [inst_1 : AddCommMonoid M] [inst_2 : Module R M] [StrongRankCondition R] {M' : Type u_3} [inst_4 : AddCommMonoid M']
  [inst_5 : Module R M'] [Module.Finite R M'] {f : M →ₗ[R] M'},
  Function.Injective ⇑f → Module.finrank R M ≤ Module.finrank R M'
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.finrank_le_finrank_of_injective

/--
info: @LinearMap.rank_range_add_rank_ker : ∀ {R : Type u_2} {M M₁ : Type u_1} [inst : Ring R] [inst_1 : AddCommGroup M]
  [inst_2 : AddCommGroup M₁] [inst_3 : Module R M] [inst_4 : Module R M₁] [HasRankNullity.{u_1, u_2} R]
  (f : M →ₗ[R] M₁), Module.rank R ↥f.range + Module.rank R ↥f.ker = Module.rank R M
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.rank_range_add_rank_ker

end BridgeCards
