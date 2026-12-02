-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.FieldTheory.Finite.Basic

/-!
# SizeCards
Lesson 36-04: the `#check` cards for the sizes the lesson uses. How many elements does the square's
group have, and how many units are there modulo `n`? When do `Nat.card` and `Fintype.card` agree,
and what is `Nat.card` of a type with infinitely many elements?
-/
namespace SizeCards

/--
info: @DihedralGroup.nat_card : ∀ {n : ℕ}, Nat.card (DihedralGroup n) = 2 * n
-/
#guard_msgs (whitespace := lax) in
#check @DihedralGroup.nat_card

/--
info: @DihedralGroup.card : ∀ {n : ℕ} [inst : NeZero n], Fintype.card (DihedralGroup n) = 2 * n
-/
#guard_msgs (whitespace := lax) in
#check @DihedralGroup.card

/--
info: ZMod.card_units_eq_totient : ∀ (n : ℕ) [NeZero n] [inst : Fintype (ZMod n)ˣ],
  Fintype.card (ZMod n)ˣ = n.totient
-/
#guard_msgs (whitespace := lax) in
#check @ZMod.card_units_eq_totient

/-- A closed claim about one number: does computation settle it? -/
example : Nat.totient 12 = 4 := by
  rfl

/--
info: @Nat.card_eq_fintype_card : ∀ {α : Type u_1} [inst : Fintype α], Nat.card α = Fintype.card α
-/
#guard_msgs (whitespace := lax) in
#check @Nat.card_eq_fintype_card

/--
info: @Nat.card_eq_zero_of_infinite : ∀ {α : Type u_1} [Infinite α], Nat.card α = 0
-/
#guard_msgs (whitespace := lax) in
#check @Nat.card_eq_zero_of_infinite

/--
info: @Subgroup.zpowers : {G : Type u_1} → [inst : Group G] → G → Subgroup G
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.zpowers

/--
info: @orderOf_dvd_natCard : ∀ {G : Type u_1} [inst : Group G] (x : G), orderOf x ∣ Nat.card G
-/
#guard_msgs (whitespace := lax) in
#check @orderOf_dvd_natCard

/--
info: @QuotientGroup.leftRel_apply : ∀ {α : Type u_1} [inst : Group α] {s : Subgroup α} {x y : α},
  (QuotientGroup.leftRel s) x y ↔ x⁻¹ * y ∈ s
-/
#guard_msgs (whitespace := lax) in
#check @QuotientGroup.leftRel_apply

end SizeCards
