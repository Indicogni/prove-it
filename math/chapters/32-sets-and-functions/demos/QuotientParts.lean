-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Order.Setoid.Basic
import Mathlib.Tactic.Common
/-!
# QuotientParts
Lesson 32-05: the parts of a quotient on the course's pin. A setoid is a relation packaged with its
proof of being an equivalence. `Quotient.mk` sends an element to its class, `Quotient.sound` and
`Quotient.exact` move between "related" and "same class", and `Quotient.lift` defines a function on
classes from one that respects the relation. Which axiom does an equation between classes rest on?
-/
namespace QuotientParts

/--
info: class Setoid.{u} (α : Sort u) : Sort (max 1 u)
number of parameters: 1
fields:
  Setoid.r : α → α → Prop
  Setoid.iseqv : Equivalence ⇑self
constructor:
  Setoid.mk.{u} {α : Sort u} (r : α → α → Prop) (iseqv : Equivalence r) : Setoid α
-/
#guard_msgs in
#print Setoid

section
variable {α : Type} {r : α → α → Prop} (h : Equivalence r) (x y z : α)

/-- info: h.refl x : r x x -/
#guard_msgs in
#check h.refl x

/-- info: h.symm : r x y → r y x -/
#guard_msgs in
#check (h.symm : r x y → r y x)

/-- info: h.trans : r x y → r y z → r x z -/
#guard_msgs in
#check (h.trans : r x y → r y z → r x z)

end

/-- info: @Quotient.mk : {α : Sort u_1} → (s : Setoid α) → α → Quotient s -/
#guard_msgs in
#check @Quotient.mk

/-- info: @Quotient.sound : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, a ≈ b → ⟦a⟧ = ⟦b⟧ -/
#guard_msgs in
#check @Quotient.sound

/-- info: @Quotient.exact : ∀ {α : Sort u_1} {s : Setoid α} {a b : α}, ⟦a⟧ = ⟦b⟧ → a ≈ b -/
#guard_msgs in
#check @Quotient.exact

section
variable {α β : Type} (s : Setoid α) (f : α → β) (h : ∀ a b, a ≈ b → f a = f b)

/-- info: Quotient.lift f h : Quotient s → β -/
#guard_msgs in
#check (Quotient.lift f h : Quotient s → β)

end

/-- Two naturals are related when they leave the same remainder on division by `n`. -/
def sameRem (n a b : ℕ) : Prop := a % n = b % n

/-- Having the same remainder is reflexive, symmetric and transitive. -/
theorem sameRem_equiv (n : ℕ) : Equivalence (sameRem n) :=
  ⟨fun _ => rfl, fun h => h.symm, fun h₁ h₂ => h₁.trans h₂⟩

/-- The relation, packaged with its proof, as a setoid on ℕ. -/
def modSetoid (n : ℕ) : Setoid ℕ := ⟨sameRem n, sameRem_equiv n⟩

/-- In the numbers modulo 5, the class of 2 is the class of 7. -/
theorem two_eq_seven : Quotient.mk (modSetoid 5) 2 = Quotient.mk (modSetoid 5) 7 := by
  apply Quotient.sound -- @at q1 -- @safe
  change 2 % 5 = 7 % 5 -- @at q2 -- @safe
  decide -- @at q3 -- @safe

/-- info: 'QuotientParts.two_eq_seven' depends on axioms: [Quot.sound] -/
#guard_msgs in
#print axioms two_eq_seven

/-- In the numbers modulo 5, the class of 2 is not the class of 3. -/
theorem two_ne_three : Quotient.mk (modSetoid 5) 2 ≠ Quotient.mk (modSetoid 5) 3 := by
  intro h -- @at r1 -- @safe
  have h' : 2 % 5 = 3 % 5 := Quotient.exact h -- @at r2 -- @safe
  revert h' -- @at r3 -- @safe
  decide -- @at r4 -- @safe

/-- The remainder modulo 5, read off a class: it does not depend on which element you picked. -/
def rem5 : Quotient (modSetoid 5) → ℕ :=
  Quotient.lift (fun a => a % 5) (fun _ _ h => h)

/-- info: 2 -/
#guard_msgs in
#eval rem5 (Quotient.mk (modSetoid 5) 12)

/-- info: ⟦12⟧ : Quotient (modSetoid 5) -/
#guard_msgs in
#check Quotient.mk (modSetoid 5) 12

end QuotientParts
