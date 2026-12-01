-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FunextTheorem
What is `funext`, the library fact behind the tactic of the same name, and what does it rest on?
And why is `intro x` not enough for an equation between two functions? What does `funext`
with no name leave in the context?
-/
namespace FunextTheorem

/--
info: funext.{u, v} {α : Sort u} {β : α → Sort v} {f g : (x : α) → β x} (h : ∀ (x : α), f x = g x) : f = g
-/
#guard_msgs in
#check funext

/-- info: 'funext' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms funext

theorem zero_add_fun : (fun x : Nat => 0 + x) = (fun x => x) := by
  funext x
  rw [Nat.zero_add]

theorem zero_add_all : ∀ x : Nat, 0 + x = x := by
  intro x
  rw [Nat.zero_add]

/-- info: 'FunextTheorem.zero_add_fun' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms zero_add_fun

/-- info: 'FunextTheorem.zero_add_all' does not depend on any axioms -/
#guard_msgs in
#print axioms zero_add_all

/-! ## `intro` on an equation between functions -/

/--
error: Tactic `introN` failed: There are no additional binders or `let` bindings in the goal to introduce

⊢ (fun x => 0 + x) = fun x => x
-/
#guard_msgs in
example : (fun x : Nat => 0 + x) = (fun x => x) := by
  intro x

/-! ## `funext` without a name -/

/--
error: unsolved goals
x✝ : Nat
⊢ 0 + x✝ = x✝
-/
#guard_msgs in
example : (fun x : Nat => 0 + x) = (fun x => x) := by
  funext
  done

example : (fun x : Nat => 0 + x) = (fun x => x) := by
  funext
  rw [Nat.zero_add]

end FunextTheorem
