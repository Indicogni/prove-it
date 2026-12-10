-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# ApiCards
Lesson 46-01, the API layer: the lemmas that say what the main definitions mean. What does
membership in the kernel unfold to? What does a linear map do to sums and to scalar multiples?
-/
namespace ApiCards

/--
info: @LinearMap.mem_ker : ∀ {R : Type u_1} {R₂ : Type u_2} {M : Type u_3} {M₂ : Type u_4} [inst : Semiring R]
  [inst_1 : Semiring R₂] [inst_2 : AddCommMonoid M] [inst_3 : AddCommMonoid M₂] [inst_4 : Module R M]
  [inst_5 : Module R₂ M₂] {τ₁₂ : R →+* R₂} {f : M →ₛₗ[τ₁₂] M₂} {y : M}, y ∈ f.ker ↔ f y = 0
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.mem_ker

/--
info: @LinearMap.mem_range : ∀ {R : Type u_1} {R₂ : Type u_2} {M : Type u_3} {M₂ : Type u_4} [inst : Semiring R]
  [inst_1 : Semiring R₂] [inst_2 : AddCommMonoid M] [inst_3 : AddCommMonoid M₂] [inst_4 : Module R M]
  [inst_5 : Module R₂ M₂] {τ₁₂ : R →+* R₂} [inst_6 : RingHomSurjective τ₁₂] {f : M →ₛₗ[τ₁₂] M₂} {x : M₂},
  x ∈ f.range ↔ ∃ y, f y = x
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.mem_range

/--
info: @LinearMap.map_add : ∀ {R : Type u_1} {S : Type u_2} {M : Type u_3} {M₃ : Type u_4} [inst : Semiring R]
  [inst_1 : Semiring S] [inst_2 : AddCommMonoid M] [inst_3 : AddCommMonoid M₃] [inst_4 : Module R M]
  [inst_5 : Module S M₃] {σ : R →+* S} (f : M →ₛₗ[σ] M₃) (x y : M), f (x + y) = f x + f y
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.map_add

/--
info: @LinearMap.map_smul : ∀ {R : Type u_1} {M : Type u_2} {M₂ : Type u_3} [inst : Semiring R] [inst_1 : AddCommMonoid M]
  [inst_2 : AddCommMonoid M₂] [inst_3 : Module R M] [inst_4 : Module R M₂] (fₗ : M →ₗ[R] M₂) (c : R) (x : M),
  fₗ (c • x) = c • fₗ x
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.map_smul

/--
info: finrank_top : ∀ (R : Type u_1) (M : Type u_2) [inst : Semiring R] [inst_1 : AddCommMonoid M] [inst_2 : Module R M],
  Module.finrank R ↥⊤ = Module.finrank R M
-/
#guard_msgs (whitespace := lax) in
#check @finrank_top

/--
info: finrank_bot : ∀ (R : Type u_1) (M : Type u_2) [inst : Semiring R] [inst_1 : AddCommMonoid M] [inst_2 : Module R M]
  [Nontrivial R], Module.finrank R ↥⊥ = 0
-/
#guard_msgs (whitespace := lax) in
#check @finrank_bot

/--
info: @Submodule.finrank_le : ∀ {R : Type u_1} {M : Type u_2} [inst : Semiring R] [inst_1 : AddCommMonoid M]
  [inst_2 : Module R M] [StrongRankCondition R] [Module.Finite R M] (s : Submodule R M),
  Module.finrank R ↥s ≤ Module.finrank R M
-/
#guard_msgs (whitespace := lax) in
#check @Submodule.finrank_le

/--
info: Module.finrank_self : ∀ (R : Type u_1) [inst : Semiring R] [StrongRankCondition R], Module.finrank R R = 1
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_self

/--
info: Module.finrank_fin_fun : ∀ (R : Type u_1) [inst : Semiring R] [StrongRankCondition R] {n : ℕ},
  Module.finrank R (Fin n → R) = n
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank_fin_fun

/--
info: @Pi.single_eq_same : ∀ {ι : Type u_1} {M : ι → Type u_2} [inst : (i : ι) → Zero (M i)] [inst_1 : DecidableEq ι] (i : ι)
  (x : M i), Pi.single i x i = x
-/
#guard_msgs (whitespace := lax) in
#check @Pi.single_eq_same

/--
info: @Pi.single_eq_of_ne : ∀ {ι : Type u_1} {M : ι → Type u_2} [inst : (i : ι) → Zero (M i)] [inst_1 : DecidableEq ι]
  {i i' : ι}, i' ≠ i → ∀ (x : M i), Pi.single i x i' = 0
-/
#guard_msgs (whitespace := lax) in
#check @Pi.single_eq_of_ne

end ApiCards
