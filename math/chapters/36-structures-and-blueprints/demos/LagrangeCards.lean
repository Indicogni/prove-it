-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.FieldTheory.Finite.Basic

/-!
# LagrangeCards
Lesson 36-04: the `#check` cards for Lagrange's theorem and the facts the lesson uses with it.
Which size does each one use: `Nat.card` or `Fintype.card`? Which hypotheses does each one ask
for before it gives you anything?
-/
namespace LagrangeCards

/--
info: @Subgroup.card_subgroup_dvd_card : ∀ {α : Type u_1} [inst : Group α] (s : Subgroup α),
  Nat.card ↥s ∣ Nat.card α
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.card_subgroup_dvd_card

/--
info: @Subgroup.card_mul_index : ∀ {G : Type u_1} [inst : Group G] (H : Subgroup G),
  Nat.card ↥H * H.index = Nat.card G
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.card_mul_index

/--
info: @pow_card_eq_one : ∀ {G : Type u_1} [inst : Group G] [inst_1 : Fintype G] {x : G},
  x ^ Fintype.card G = 1
-/
#guard_msgs (whitespace := lax) in
#check @pow_card_eq_one

/--
info: ZMod.card_units : ∀ (p : ℕ) [inst : Fact (Nat.Prime p)], Fintype.card (ZMod p)ˣ = p - 1
-/
#guard_msgs (whitespace := lax) in
#check @ZMod.card_units

/--
info: @ZMod.pow_card_sub_one_eq_one : ∀ {p : ℕ} [inst : Fact (Nat.Prime p)] {a : ZMod p},
  a ≠ 0 → a ^ (p - 1) = 1
-/
#guard_msgs (whitespace := lax) in
#check @ZMod.pow_card_sub_one_eq_one

end LagrangeCards
