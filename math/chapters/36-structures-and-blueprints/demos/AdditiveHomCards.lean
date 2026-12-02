-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.ZMod.Basic

/-!
# AdditiveHomCards
Lesson 36-03: the `#check` cards for the library facts behind the checksum and the clock. What does
an additive homomorphism promise about a sum? What is reduction modulo `n` as a map, and when does
it give `0`? Why does a sum of sums split?
-/
namespace AdditiveHomCards

/--
info: @map_add : ∀ {M : Type u_1} {N : Type u_2} {F : Type u_3} [inst : Add M] [inst_1 : Add N]
  [inst_2 : FunLike F M N] [AddHomClass F M N] (f : F) (x y : M), f (x + y) = f x + f y
-/
#guard_msgs (whitespace := lax) in
#check @map_add

/--
info: @Int.coe_castAddHom : ∀ {α : Type u_1} [inst : AddGroupWithOne α], ⇑(Int.castAddHom α) = fun x => ↑x
-/
#guard_msgs (whitespace := lax) in
#check @Int.coe_castAddHom

/--
info: ZMod.intCast_zmod_eq_zero_iff_dvd : ∀ (a : ℤ) (b : ℕ), ↑a = 0 ↔ ↑b ∣ a
-/
#guard_msgs (whitespace := lax) in
#check @ZMod.intCast_zmod_eq_zero_iff_dvd

/--
info: @Finset.sum_add_distrib : ∀ {ι : Type u_1} {M : Type u_2} {s : Finset ι} [inst : AddCommMonoid M]
  {f g : ι → M}, ∑ x ∈ s, (f x + g x) = ∑ x ∈ s, f x + ∑ x ∈ s, g x
-/
#guard_msgs (whitespace := lax) in
#check @Finset.sum_add_distrib

/-! ## The same idea, written with `+`

Mathlib keeps a multiplicative class and an additive class side by side. Is `ℤ` under `+` a
`Group`, or an `AddGroup`? And what is the additive twin of `mul_inv_rev`? -/

/-- The integers under `+`: Lean finds an `AddGroup` instance. -/
example : AddGroup ℤ := inferInstance

/--
info: @neg_add_rev : ∀ {G : Type u_1} [inst : SubtractionMonoid G] (a b : G), -(a + b) = -b + -a
-/
#guard_msgs (whitespace := lax) in
#check @neg_add_rev

/-- `Multiplicative A` is `A` with its `+` renamed `*`. Which class does Lean find for the
remainders modulo 3, renamed this way? -/
example : Group (Multiplicative (ZMod 3)) := inferInstance

end AdditiveHomCards
