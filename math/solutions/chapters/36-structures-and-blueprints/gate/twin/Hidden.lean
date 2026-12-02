-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace StructuresGateTwin.Hidden
open StructuresGateTwin

/-- `Bool` with "exclusive or" as its multiplication and `false` as its one: a two-element
`RightGroup`, so the hypothesis `[RightGroup G]` of Part A can hold. -/
instance : RightGroup Bool where
  mul := fun a b => xor a b
  one := false
  inv := fun a => a
  mul_assoc := by
    intro a b c
    cases a <;> cases b <;> cases c <;> rfl
  mul_one := by
    intro a
    cases a <;> rfl
  mul_inv_cancel := by
    intro a
    cases a <;> rfl

/-- Witness: the left inverse law, applied in the two-element `RightGroup`. -/
-- @lesson 36-01
theorem inv_mul_cancel_witness : true⁻¹ * true = (1 : Bool) :=
  RightGroup.inv_mul_cancel true

/-- Witness: the left identity law, applied in the two-element `RightGroup`. -/
-- @lesson 36-01
theorem one_mul_witness : (1 : Bool) * true = true :=
  RightGroup.one_mul true

/-- Witness: the hypothesis of `respects_add` can hold. -/
-- @lesson 36-03
theorem respects_add_witness : (fun z : ℤ => (z, z)) (3 + 4) =
    (fun z : ℤ => (z, z)) 3 + (fun z : ℤ => (z, z)) 4 :=
  respects_add holds_diag 3 4

/-- Witness: the hypothesis of `kills_family` can hold, at `c = 0`. -/
-- @lesson 36-03
theorem kills_family_witness : ¬ IsRingHom (fun z : ℤ => 0 * z) :=
  kills_family 0 (by decide)

/-- Your theorem about negatives, at a number the file does not name. -/
-- @lesson 36-03
theorem diag_of_neg_seven : ((-7, -7) : ℤ × ℤ) = -((7, 7) : ℤ × ℤ) :=
  diag_of_neg 7

/-- Your theorem about reading `-a`, in `ℤ × ℤ`. -/
-- @lesson 36-03
theorem cast_of_neg_prod (a : ℤ) : ((-a : ℤ) : ℤ × ℤ) = -((a : ℤ) : ℤ × ℤ) :=
  cast_of_neg (ℤ × ℤ) a

/-! Your three statements, restated for every ring with the README's argument order. A
statement narrower than "every ring" (only `ℤ` and `ℤ × ℤ`, only commutative rings, or a definition
with an extra clause that forces one) fails here. -/

/-- The identity map of every ring. -/
-- @lesson 36-03
theorem isRingHom_id_every {R : Type} [Ring R] : IsRingHom (fun x : R => x) :=
  isRingHom_id

/-- Composition, for every three rings. -/
-- @lesson 36-03
theorem isRingHom_comp_every {A B C : Type} [Ring A] [Ring B] [Ring C] {f : A → B} {g : B → C}
    (hf : IsRingHom f) (hg : IsRingHom g) : IsRingHom (fun x => g (f x)) :=
  isRingHom_comp hf hg

/-- Negatives, for every two rings. -/
-- @lesson 36-03
theorem map_neg_every {R S : Type} [Ring R] [Ring S] {f : R → S} (hf : IsRingHom f) (a : R) :
    f (-a) = -f a :=
  map_neg_of_isRingHom hf a

end StructuresGateTwin.Hidden
