-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Algebra.Field.ZMod
import Mathlib.FieldTheory.Finiteness

/-!
# ParityKernel
Lesson 46-01, the code lens: the parity check on four-bit words as a linear map over `ZMod 2`.
How many words pass the check? This file answers without listing a single word: it finds the
dimension of the kernel, then turns a dimension into a count.
-/
namespace ParityKernel

/--
info: @Module.natCard_eq_pow_finrank : ∀ {K : Type u_1} {V : Type u_2} [inst : DivisionRing K] [inst_1 : AddCommGroup V]
  [inst_2 : Module K V] [Module.Finite K V], Nat.card V = Nat.card K ^ Module.finrank K V
-/
#guard_msgs (whitespace := lax) in
#check @Module.natCard_eq_pow_finrank

/--
info: Nat.card_zmod : ∀ (n : ℕ), Nat.card (ZMod n) = n
-/
#guard_msgs (whitespace := lax) in
#check @Nat.card_zmod

open Module

/-- The parity check: the sum of the four bits of a word, in `ZMod 2`. -/
def parity : (Fin 4 → ZMod 2) →ₗ[ZMod 2] ZMod 2 where
  toFun v := v 0 + v 1 + v 2 + v 3
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

/-- Is every bit, 0 or 1, the parity of some word? -/
theorem parity_surjective : Function.Surjective parity := by
  intro b
  refine ⟨![b, 0, 0, 0], ?_⟩
  simp [parity]

/-- How many independent directions do the words that pass the check fill? -/
theorem finrank_ker_parity : finrank (ZMod 2) (LinearMap.ker parity) = 3 := by
  have h := LinearMap.finrank_range_add_finrank_ker parity -- @at p1
  rw [LinearMap.range_eq_top.mpr parity_surjective] at h -- @at p2
  rw [finrank_top, Module.finrank_self, Module.finrank_fin_fun] at h -- @at p3
  omega -- @at p4

/-- How many words pass the check? -/
theorem card_ker_parity : Nat.card (LinearMap.ker parity) = 2 ^ 3 := by
  rw [Module.natCard_eq_pow_finrank (K := ZMod 2)] -- @at c1
  rw [finrank_ker_parity, Nat.card_zmod] -- @at c2

end ParityKernel
