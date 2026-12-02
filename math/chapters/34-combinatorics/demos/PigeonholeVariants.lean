-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PigeonholeVariants
More cards for lesson 34-03: the definitions behind "f maps s into t" and "f is injective on s",
as `#print` shows them; three small facts the lesson's examples use; and two relatives of the
pigeonhole lemma, one for finite types and one that counts how crowded the fullest hole is. Which
hypotheses does each one ask for?
-/
namespace PigeonholeVariants

/--
info: def Set.MapsTo.{u, v} : {α : Type u} → {β : Type v} → (α → β) → Set α → Set β → Prop :=
fun {α} {β} f s t => ∀ ⦃x : α⦄, x ∈ s → f x ∈ t
-/
#guard_msgs (whitespace := lax) in
#print Set.MapsTo

/--
info: def Set.InjOn.{u, v} : {α : Type u} → {β : Type v} → (α → β) → Set α → Prop :=
fun {α} {β} f s => ∀ ⦃x₁ : α⦄, x₁ ∈ s → ∀ ⦃x₂ : α⦄, x₂ ∈ s → f x₁ = f x₂ → x₁ = x₂
-/
#guard_msgs (whitespace := lax) in
#print Set.InjOn

/-- info: Nat.mod_lt (x : ℕ) {y : ℕ} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt

/-- info: @Ne.symm : ∀ {α : Sort u_1} {a b : α}, a ≠ b → b ≠ a -/
#guard_msgs in
#check @Ne.symm

/-- info: @Set.mem_Iio : ∀ {α : Type u_1} [inst : Preorder α] {b x : α}, x ∈ Set.Iio b ↔ x < b -/
#guard_msgs in
#check @Set.mem_Iio

/--
info: @Fintype.exists_ne_map_eq_of_card_lt : ∀ {α : Type u_1} {β : Type u_2} [inst : Fintype α]
  [inst_1 : Fintype β] (f : α → β), Fintype.card β < Fintype.card α → ∃ x y, x ≠ y ∧ f x = f y
-/
#guard_msgs (whitespace := lax) in
#check @Fintype.exists_ne_map_eq_of_card_lt

/--
info: @Finset.exists_lt_card_fiber_of_mul_lt_card_of_maps_to : ∀ {α : Type u_1} {β : Type u_2}
  [inst : DecidableEq β] {s : Finset α} {t : Finset β} {f : α → β} {n : ℕ},
  (∀ a ∈ s, f a ∈ t) → t.card * n < s.card → ∃ y ∈ t, n < {x ∈ s | f x = y}.card
-/
#guard_msgs (whitespace := lax) in
#check @Finset.exists_lt_card_fiber_of_mul_lt_card_of_maps_to

end PigeonholeVariants
