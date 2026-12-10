-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AxiomPrints
Lesson 41-03: the three standard axioms as Lean prints them, and the quotient primitives the
kernel has built in. Read each statement aloud. Which one is about propositions, which about
quotients, which about picking an element? Which of the quotient names is an axiom, and which are
primitives with a computation rule?
-/
namespace AxiomPrints

/-- info: axiom propext : ∀ {a b : Prop}, (a ↔ b) → a = b -/
#guard_msgs in
#print propext

/--
info: axiom Quot.sound.{u} : ∀ {α : Sort u} {r : α → α → Prop} {a b : α}, r a b → Quot.mk r a = Quot.mk r b
-/
#guard_msgs in
#print Quot.sound

/-- info: axiom Classical.choice.{u} : {α : Sort u} → Nonempty α → α -/
#guard_msgs in
#print Classical.choice

/-- info: Quotient primitive Quot.{u} : {α : Sort u} → (α → α → Prop) → Sort u -/
#guard_msgs in
#print Quot

/-- info: Quotient primitive Quot.mk.{u} : {α : Sort u} → (r : α → α → Prop) → α → Quot r -/
#guard_msgs in
#print Quot.mk

/--
info: Quotient primitive Quot.lift.{u, v} : {α : Sort u} →
  {r : α → α → Prop} → {β : Sort v} → (f : α → β) → (∀ (a b : α), r a b → f a = f b) → Quot r → β
-/
#guard_msgs in
#print Quot.lift

/--
info: Quotient primitive Quot.ind.{u} : ∀ {α : Sort u} {r : α → α → Prop} {β : Quot r → Prop},
  (∀ (a : α), β (Quot.mk r a)) → ∀ (q : Quot r), β q
-/
#guard_msgs in
#print Quot.ind

/--
info: inductive Nonempty.{u} : Sort u → Prop
number of parameters: 1
constructors:
Nonempty.intro : ∀ {α : Sort u} (val : α), Nonempty α
-/
#guard_msgs in
#print Nonempty

/-- `Quot.lift` computes on `Quot.mk`: the kernel's rule for quotients. -/
theorem lift_mk (f : Nat → Nat) (h : ∀ a b : Nat, a % 5 = b % 5 → f a = f b) :
    Quot.lift f h (Quot.mk (fun a b : Nat => a % 5 = b % 5) 7) = f 7 := rfl

/-- info: 'AxiomPrints.lift_mk' does not depend on any axioms -/
#guard_msgs in
#print axioms lift_mk

end AxiomPrints
