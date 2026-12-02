-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Algebra.Group.Nat.Even
/-!
# SetIsABox
Lesson 32-01: what `Set α` is on the course's Mathlib pin, read from `#print` and `#check`. How is a
set of natural numbers built, what does set-builder notation write for you, and what does `∈` give
back? Also on this page: what `Even` means, a proof of membership with no tactic at all, and
`Set.ext`, the rule for proving two sets equal, with the axioms it rests on.
-/
namespace SetIsABox

/--
info: structure Set.{u} (α : Type u) : Type u
number of parameters: 1
fields:
  Set.Mem : α → Prop
constructor:
  Set.ofPred.{u} {α : Type u} (Mem : α → Prop) : Set α
-/
#guard_msgs in
#print Set

/-- info: {n | Even n} : Set ℕ -/
#guard_msgs in
#check {n : ℕ | Even n}

/-- info: @Set.mem_ofPred_eq : ∀ {α : Type u_1} {x : α} {p : α → Prop}, (x ∈ {y | p y}) = p x -/
#guard_msgs in
#check @Set.mem_ofPred_eq

/--
info: def Even.{u_2} : {α : Type u_2} → [Add α] → α → Prop :=
fun {α} [Add α] a => ∃ r, a = r + r
-/
#guard_msgs in
#print Even

/-- `10` is in the set of even numbers. The proof is a witness and a computation. -/
theorem ten_mem_evens : (10 : ℕ) ∈ {n : ℕ | Even n} := ⟨5, rfl⟩

/-- info: @Nat.even_iff : ∀ {n : ℕ}, Even n ↔ n % 2 = 0 -/
#guard_msgs in
#check @Nat.even_iff

/-- info: Set.ext.{u} {α : Type u} {a b : Set α} (h : ∀ (x : α), x ∈ a ↔ x ∈ b) : a = b -/
#guard_msgs in
#check Set.ext

/-- info: 'Set.ext' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms Set.ext

/-! Function extensionality is a theorem in Lean, not an axiom. Which axiom is it proved from? -/

/-- info: 'funext' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms funext

end SetIsABox
