-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.Algebra.Group.Subgroup.ZPowers.Basic
import Mathlib.Algebra.Group.Subgroup.Finite
import Mathlib.Data.Nat.Prime.Defs

/-!
# BlueprintCards
Lesson 36-05: the `#check` cards of the library facts the blueprint of "a group of prime size is
cyclic" stands on, under the blueprint's own imports. Which hypotheses does each one ask for
before it gives you anything?
-/
namespace BlueprintCards

/-- info: @Subgroup.zpowers : {G : Type u_1} → [inst : Group G] → G → Subgroup G -/
#guard_msgs (whitespace := lax) in
#check @Subgroup.zpowers

/--
info: @Nat.Prime.eq_one_or_self_of_dvd : ∀ {p : ℕ}, Nat.Prime p → ∀ (m : ℕ), m ∣ p → m = 1 ∨ m = p
-/
#guard_msgs (whitespace := lax) in
#check @Nat.Prime.eq_one_or_self_of_dvd

/--
info: @Subgroup.eq_bot_of_card_eq : ∀ {G : Type u_1} [inst : Group G] (H : Subgroup G),
  Nat.card ↥H = 1 → H = ⊥
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.eq_bot_of_card_eq

/--
info: @Subgroup.eq_top_of_card_eq : ∀ {G : Type u_1} [inst : Group G] (H : Subgroup G) [Finite ↥H],
  Nat.card ↥H = Nat.card G → H = ⊤
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.eq_top_of_card_eq

/--
info: @Subgroup.zpowers_eq_bot : ∀ {G : Type u_1} [inst : Group G] {g : G},
  Subgroup.zpowers g = ⊥ ↔ g = 1
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.zpowers_eq_bot

/-- info: @Nat.finite_of_card_ne_zero : ∀ {α : Type u_1}, Nat.card α ≠ 0 → Finite α -/
#guard_msgs (whitespace := lax) in
#check @Nat.finite_of_card_ne_zero

/--
info: @inv_eq_of_mul_eq_one_right : ∀ {G : Type u_1} [inst : DivisionMonoid G] {a b : G},
  a * b = 1 → a⁻¹ = b
-/
#guard_msgs (whitespace := lax) in
#check @inv_eq_of_mul_eq_one_right

/--
info: @mul_inv_rev : ∀ {G : Type u_1} [inst : DivisionMonoid G] (a b : G), (a * b)⁻¹ = b⁻¹ * a⁻¹
-/
#guard_msgs (whitespace := lax) in
#check @mul_inv_rev

end BlueprintCards
