-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# HierarchyCards
Lesson 46-01, the hierarchy layer of an area: which structures carry the operations? What is a
linear map in Mathlib, field by field? Which instance makes `Fin 3 → ℚ` a vector space over `ℚ`,
and which one says it is finite-dimensional? What does `Module.finrank` take as arguments?
-/
namespace HierarchyCards

/--
info: structure LinearMap.{u_14, u_15, u_16, u_17} {R : Type u_14} {S : Type u_15} [Semiring R] [Semiring S] (σ : R →+* S)
  (M : Type u_16) (M₂ : Type u_17) [AddCommMonoid M] [AddCommMonoid M₂] [Module R M] [Module S M₂] :
  Type (max u_16 u_17)
number of parameters: 11
parents:
  LinearMap.toAddHom : M →ₙ+ M₂
  LinearMap.toMulActionHom : M →ₑ[⇑σ] M₂
fields:
  AddHom.toFun : M → M₂
  AddHom.map_add' : ∀ (x y : M), self.toFun (x + y) = self.toFun x + self.toFun y
  MulActionHom.map_smul' : ∀ (m : R) (x : M), self.toFun (m • x) = σ m • self.toFun x
constructor:
  LinearMap.mk.{u_14, u_15, u_16, u_17} {R : Type u_14} {S : Type u_15} [Semiring R] [Semiring S] {σ : R →+* S}
    {M : Type u_16} {M₂ : Type u_17} [AddCommMonoid M] [AddCommMonoid M₂] [Module R M] [Module S M₂]
    (toAddHom : M →ₙ+ M₂) (map_smul' : ∀ (m : R) (x : M), toAddHom.toFun (m • x) = σ m • toAddHom.toFun x) : M →ₛₗ[σ] M₂
field notation resolution order:
  LinearMap, AddHom, MulActionHom
-/
#guard_msgs (whitespace := lax) in
#print LinearMap

/--
info: Module.finrank : (R : Type u_1) → (M : Type u_2) → [inst : Semiring R] → [inst_1 : AddCommMonoid M] → [Module R M] → ℕ
-/
#guard_msgs (whitespace := lax) in
#check @Module.finrank

/-- info: Pi.Function.module (Fin 3) ℚ ℚ -/
#guard_msgs (whitespace := lax) in
#synth Module ℚ (Fin 3 → ℚ)

/-- info: FiniteDimensional.finiteDimensional_pi' ℚ fun a => ℚ -/
#guard_msgs (whitespace := lax) in
#synth FiniteDimensional ℚ (Fin 3 → ℚ)

/--
info: @LinearMap.ker : {R : Type u_1} →
  {R₂ : Type u_2} →
    {M : Type u_3} →
      {M₂ : Type u_4} →
        [inst : Semiring R] →
          [inst_1 : Semiring R₂] →
            [inst_2 : AddCommMonoid M] →
              [inst_3 : AddCommMonoid M₂] →
                [inst_4 : Module R M] → [inst_5 : Module R₂ M₂] → {τ₁₂ : R →+* R₂} → (M →ₛₗ[τ₁₂] M₂) → Submodule R M
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.ker

/--
info: @LinearMap.range : {R : Type u_1} →
  {R₂ : Type u_2} →
    {M : Type u_3} →
      {M₂ : Type u_4} →
        [inst : Semiring R] →
          [inst_1 : Semiring R₂] →
            [inst_2 : AddCommMonoid M] →
              [inst_3 : AddCommMonoid M₂] →
                [inst_4 : Module R M] →
                  [inst_5 : Module R₂ M₂] →
                    {τ₁₂ : R →+* R₂} → [RingHomSurjective τ₁₂] → (M →ₛₗ[τ₁₂] M₂) → Submodule R₂ M₂
-/
#guard_msgs (whitespace := lax) in
#check @LinearMap.range

/--
info: @[reducible] def FiniteDimensional.{u_1, u_2} : (K : Type u_1) →
  (V : Type u_2) → [inst : DivisionRing K] → [inst_1 : AddCommGroup V] → [Module K V] → Prop :=
fun K V [DivisionRing K] [AddCommGroup V] [Module K V] => Module.Finite K V
-/
#guard_msgs (whitespace := lax) in
#print FiniteDimensional

example (V : Type) [AddCommGroup V] [Module ℚ V] : FiniteDimensional ℚ V = Module.Finite ℚ V :=
  rfl

end HierarchyCards
