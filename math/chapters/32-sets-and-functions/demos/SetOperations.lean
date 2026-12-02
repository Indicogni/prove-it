-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# SetOperations
Lesson 32-02: how Mathlib defines intersection `∩`, union `∪`, complement `ᶜ` and difference `\`
on sets, read from `#print`, and the four membership lemmas that turn each one into a connective.
Compare each definition with the connective inside its braces.
-/
namespace SetOperations

/--
info: protected def Set.inter.{u} : {α : Type u} → Set α → Set α → Set α :=
fun {α} s₁ s₂ => {a | a ∈ s₁ ∧ a ∈ s₂}
-/
#guard_msgs in
#print Set.inter

/--
info: protected def Set.union.{u} : {α : Type u} → Set α → Set α → Set α :=
fun {α} s₁ s₂ => {a | a ∈ s₁ ∨ a ∈ s₂}
-/
#guard_msgs in
#print Set.union

/--
info: protected def Set.compl.{u} : {α : Type u} → Set α → Set α :=
fun {α} s => {a | ¬a ∈ s}
-/
#guard_msgs in
#print Set.compl

/--
info: protected def Set.diff.{u} : {α : Type u} → Set α → Set α → Set α :=
fun {α} s t => {a | a ∈ s ∧ ¬a ∈ t}
-/
#guard_msgs in
#print Set.diff

/-- info: @Set.mem_inter_iff : ∀ {α : Type u_1} (x : α) (a b : Set α), x ∈ a ∩ b ↔ x ∈ a ∧ x ∈ b -/
#guard_msgs in
#check @Set.mem_inter_iff

/-- info: @Set.mem_union : ∀ {α : Type u_1} (x : α) (a b : Set α), x ∈ a ∪ b ↔ x ∈ a ∨ x ∈ b -/
#guard_msgs in
#check @Set.mem_union

/-- info: @Set.mem_compl_iff : ∀ {α : Type u_1} (s : Set α) (x : α), x ∈ sᶜ ↔ ¬x ∈ s -/
#guard_msgs in
#check @Set.mem_compl_iff

/-- info: @Set.mem_sdiff : ∀ {α : Type u_1} {s t : Set α} (x : α), x ∈ s \ t ↔ x ∈ s ∧ ¬x ∈ t -/
#guard_msgs in
#check @Set.mem_sdiff

/--
info: protected def Set.Subset.{u} : {α : Type u} → Set α → Set α → Prop :=
fun {α} s₁ s₂ => ∀ ⦃a : α⦄, a ∈ s₁ → a ∈ s₂
-/
#guard_msgs in
#print Set.Subset

end SetOperations
