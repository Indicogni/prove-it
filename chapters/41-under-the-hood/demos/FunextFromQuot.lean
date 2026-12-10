-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FunextFromQuot
Lesson 41-03: function extensionality, "two functions that agree at every input are equal", is
not one of Lean's axioms. It is a theorem. What is its axiom list, and where in its proof does
that axiom appear?
-/
namespace FunextFromQuot

/-- info: 'funext' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms funext

/--
info: theorem funext.{u, v} : ∀ {α : Sort u} {β : α → Sort v} {f g : (x : α) → β x}, (∀ (x : α), f x = g x) → f = g :=
fun {α} {β} {f g} h =>
  let eqv := fun f g => ∀ (x : α), f x = g x;
  let extfunApp := fun f x => f.liftOn (fun f => f x) fun x_1 x_2 h => h x;
  congrArg extfunApp (Quot.sound h)
-/
#guard_msgs in
#print funext

end FunextFromQuot
