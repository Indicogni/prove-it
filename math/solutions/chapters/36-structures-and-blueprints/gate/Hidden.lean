-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace StructuresGate.Hidden
open StructuresGate

/-- `Bool` with "exclusive or" as its multiplication and `false` as its one: a two-element
`LeftGroup`, so the hypothesis `[LeftGroup G]` of Part A can hold. -/
instance : LeftGroup Bool where
  mul := fun a b => xor a b
  one := false
  inv := fun a => a
  mul_assoc := by
    intro a b c
    cases a <;> cases b <;> cases c <;> rfl
  one_mul := by
    intro a
    cases a <;> rfl
  inv_mul_cancel := by
    intro a
    cases a <;> rfl

/-- Witness: the right inverse law, applied in the two-element `LeftGroup`. -/
-- @lesson 36-01
theorem mul_inv_cancel_witness : true * true⁻¹ = (1 : Bool) :=
  LeftGroup.mul_inv_cancel true

/-- Witness: the right identity law, applied in the two-element `LeftGroup`. -/
-- @lesson 36-01
theorem mul_one_witness : true * (1 : Bool) = true :=
  LeftGroup.mul_one true

/-- Witness: the hypothesis of `respects_mul` can hold. -/
-- @lesson 36-03
theorem respects_mul_witness :
    (fun n : ℕ => n ^ 2) (3 * 4) = (fun n : ℕ => n ^ 2) 3 * (fun n : ℕ => n ^ 2) 4 :=
  respects_mul (holds_family 2) 3 4

/-- Witness: the hypothesis of `kills_family` can hold. -/
-- @lesson 36-03
theorem kills_family_witness : ¬ IsMonoidHom (fun _ : ℕ => (0 : ℕ)) :=
  kills_family 0 (by decide)

/-- Your theorems about composition and powers, used again. -/
-- @lesson 36-03
theorem square_of_pow_zero : (5 ^ 0) ^ 2 = (5 ^ 2) ^ 0 :=
  square_of_pow 5 0

/-- The size of a negative power: `(-2) ^ 3` has size `2 ^ 3`. -/
-- @lesson 36-03
theorem natAbs_of_pow_neg : ((-2 : ℤ) ^ 3).natAbs = (2 : ℕ) ^ 3 :=
  natAbs_of_pow (-2) 3

/-! Your three statements, restated for every monoid with the README's argument order. A
statement narrower than "every monoid" (only `ℕ` and `ℤ`, only commutative monoids, or a
definition with an extra clause that forces one) fails here. -/

/-- The identity map of every monoid. -/
-- @lesson 36-03
theorem isMonoidHom_id_every {M : Type} [Monoid M] : IsMonoidHom (fun x : M => x) :=
  isMonoidHom_id

/-- Composition, for every three monoids. -/
-- @lesson 36-03
theorem isMonoidHom_comp_every {A B C : Type} [Monoid A] [Monoid B] [Monoid C] {f : A → B}
    {g : B → C} (hf : IsMonoidHom f) (hg : IsMonoidHom g) : IsMonoidHom (fun x => g (f x)) :=
  isMonoidHom_comp hf hg

/-- Powers, for every two monoids. -/
-- @lesson 36-03
theorem map_pow_every {M N : Type} [Monoid M] [Monoid N] {f : M → N} (hf : IsMonoidHom f)
    (a : M) (n : ℕ) : f (a ^ n) = f a ^ n :=
  map_pow_of_isMonoidHom hf a n

end StructuresGate.Hidden
