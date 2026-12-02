-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# FunctionWords
Lesson 32-03: the definitions behind the words image, preimage, injective, surjective, left inverse
and composition, as Lean shows them on the course's pin. The `#print` lines show two definitions in
full. The theorems proved by `rfl` or by `fun h => h` show the others: Lean accepts them because
each side is, by definition, the same statement. Read each one as a sentence before the lesson does.
-/
namespace FunctionWords

/--
info: def Function.Injective.{u_1, u_2} : {α : Sort u_1} → {β : Sort u_2} → (α → β) → Prop :=
fun {α} {β} f => ∀ ⦃a₁ a₂ : α⦄, f a₁ = f a₂ → a₁ = a₂
-/
#guard_msgs in
#print Function.Injective

/--
info: def Function.Surjective.{u_1, u_2} : {α : Sort u_1} → {β : Sort u_2} → (α → β) → Prop :=
fun {α} {β} f => ∀ (b : β), ∃ a, f a = b
-/
#guard_msgs in
#print Function.Surjective

section
variable {α β γ : Type} (f : α → β) (g : β → γ) (s : Set α) (t : Set β) (a : α) (y : β)

/-- info: Set.mem_image f s y : y ∈ f '' s ↔ ∃ x, x ∈ s ∧ f x = y -/
#guard_msgs in
#check Set.mem_image f s y

/-- The image of `s` under `f`, by definition. -/
theorem image_is (f : α → β) (s : Set α) : f '' s = {y | ∃ x, x ∈ s ∧ f x = y} := rfl

/-- The preimage of `t` under `f`, by definition. -/
theorem preimage_is (f : α → β) (t : Set β) : f ⁻¹' t = {x | f x ∈ t} := rfl

/-- Membership in a preimage is membership of the value: the two sides are the same statement. -/
theorem mem_preimage_same (f : α → β) (t : Set β) (a : α) : a ∈ f ⁻¹' t ↔ f a ∈ t :=
  ⟨fun h => h, fun h => h⟩

/-- `g` is a left inverse of `f` when `g` undoes `f` at every point. -/
theorem leftInverse_is (g : β → α) (f : α → β) :
    Function.LeftInverse g f ↔ ∀ x, g (f x) = x :=
  ⟨fun h => h, fun h => h⟩

/-- Composition applies the right-hand function first. -/
theorem comp_is (g : β → γ) (f : α → β) (a : α) : (g ∘ f) a = g (f a) := rfl

end

end FunctionWords
