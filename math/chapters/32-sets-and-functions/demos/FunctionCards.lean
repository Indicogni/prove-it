-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Algebra.GroupWithZero.Defs
import Mathlib.Algebra.Ring.Int.Defs
/-!
# FunctionCards
Lesson 32-03: the library names the lesson uses beside the words of `demos/FunctionWords.lean`,
as `#check` and `#print` show them on the course's pin. Each `#check` is applied to variables, so
it prints the statement in the variables' names. Read each line as a sentence: what does it give
you, and what does it ask for?
-/
namespace FunctionCards

section
variable {α β γ : Type} (f : α → β) (g : β → γ) (s t : Set α) (u : Set β) (a : α) (b : β)
variable (ha : a ∈ s)

/-- info: Set.mem_preimage : a ∈ f ⁻¹' u ↔ f a ∈ u -/
#guard_msgs in
#check (Set.mem_preimage : a ∈ f ⁻¹' u ↔ f a ∈ u)

/-- info: Set.mem_image_of_mem f ha : f a ∈ f '' s -/
#guard_msgs in
#check Set.mem_image_of_mem f ha

/-- info: Set.mem_range : b ∈ Set.range f ↔ ∃ y, f y = b -/
#guard_msgs in
#check (Set.mem_range : b ∈ Set.range f ↔ ∃ y, f y = b)

/-- info: Set.inter_comm s t : s ∩ t = t ∩ s -/
#guard_msgs in
#check Set.inter_comm s t

/-- info: Function.comp_apply : (g ∘ f) a = g (f a) -/
#guard_msgs in
#check (Function.comp_apply : (g ∘ f) a = g (f a))

/--
info: def Function.Bijective.{u₁, u₂} : {α : Sort u₁} → {β : Sort u₂} → (α → β) → Prop :=
fun {α} {β} f => Function.Injective f ∧ Function.Surjective f
-/
#guard_msgs in
#print Function.Bijective

/-- `g` is a right inverse of `f` when `f` undoes `g` at every point. -/
theorem rightInverse_is (f : α → β) (g : β → α) :
    Function.RightInverse g f ↔ ∀ y, f (g y) = y :=
  ⟨fun h => h, fun h => h⟩

end

section
variable (x y : ℤ)

/-- info: mul_eq_zero : x * y = 0 ↔ x = 0 ∨ y = 0 -/
#guard_msgs in
#check (mul_eq_zero : x * y = 0 ↔ x = 0 ∨ y = 0)

end

/-- info: @Function.cantor_injective : ∀ {α : Type u_1} (f : Set α → α), ¬Function.Injective f -/
#guard_msgs in
#check @Function.cantor_injective

/-! Maps on a subset. A Lean function is total on its type, so injective, onto and "lands in" on
a subset are separate words. -/

section
variable {α β : Type} (f : α → β) (s : Set α) (t : Set β)

/--
info: def Set.InjOn.{u, v} : {α : Type u} → {β : Type v} → (α → β) → Set α → Prop :=
fun {α} {β} f s => ∀ ⦃x₁ : α⦄, x₁ ∈ s → ∀ ⦃x₂ : α⦄, x₂ ∈ s → f x₁ = f x₂ → x₁ = x₂
-/
#guard_msgs in
#print Set.InjOn

/-- info: Set.SurjOn f s t : Prop -/
#guard_msgs in
#check Set.SurjOn f s t

/-- info: Set.MapsTo f s t : Prop -/
#guard_msgs in
#check Set.MapsTo f s t

/-- "Unique ids inside the database `db`", as the id lookup states it, is `Set.InjOn` of the id
map on `db`: the same statement with the binders written out. -/
theorem injOn_iff (db : Set α) :
    Set.InjOn f db ↔ ∀ a ∈ db, ∀ b ∈ db, f a = f b → a = b :=
  ⟨fun h _ ha _ hb hab => h ha hb hab, fun h _ ha _ hb hab => h _ ha _ hb hab⟩

end

end FunctionCards
