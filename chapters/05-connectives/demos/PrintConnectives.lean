-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintConnectives
What Lean says each connective is, and the `#check` card of every library constant chapter 05
introduces (AUTHORING §3.7 rule 6). Every output is pinned with `#guard_msgs`, so lessons quote
these blocks verbatim and a toolchain change that alters any of them fails
`./prove dev facts --check`. Sections follow the lesson that first shows each card.
-/
namespace PrintConnectives

/-! ## 05-01: conjunction is a structure with two fields -/

/--
info: structure And (a b : Prop) : Prop
number of parameters: 2
fields:
  And.left : a
  And.right : b
constructor:
  And.intro {a b : Prop} (left : a) (right : b) : a ∧ b
-/
#guard_msgs in
#print And

/-- info: And.intro {a b : Prop} (left : a) (right : b) : a ∧ b -/
#guard_msgs in
#check And.intro

/-- info: And.left {a b : Prop} (self : a ∧ b) : a -/
#guard_msgs in
#check And.left

/-! ## 05-01: what `a ∣ b` means on `Nat`, and the conventions at 0 -/

/--
info: @[instance_reducible] def Nat.instDvd : Dvd Nat :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd

/-- Every number divides 0 (take `c = 0`), 0 divides only 0, and 0 divides 0. -/
example : 5 ∣ 0 := by decide
example : ¬ 0 ∣ 5 := by decide
example : 0 ∣ 0 := by decide

/-! ## 05-02: disjunction is an inductive type with two constructors -/

/--
info: inductive Or : Prop → Prop → Prop
number of parameters: 2
constructors:
Or.inl : ∀ {a b : Prop}, a → a ∨ b
Or.inr : ∀ {a b : Prop}, b → a ∨ b
-/
#guard_msgs in
#print Or

/-- info: Or.inl {a b : Prop} (h : a) : a ∨ b -/
#guard_msgs in
#check Or.inl

/-- info: Or.inr {a b : Prop} (h : b) : a ∨ b -/
#guard_msgs in
#check Or.inr

/-! ## 05-03: `False` has no constructors, and `¬` is defined from `→` -/

/--
info: inductive False : Prop
number of parameters: 0
constructors:
-/
#guard_msgs in
#print False

/--
info: @[implicit_reducible] def Not : Prop → Prop :=
fun a => a → False
-/
#guard_msgs in
#print Not

/-- info: False.elim.{u} {C : Sort u} (h : False) : C -/
#guard_msgs in
#check False.elim

/-- info: absurd.{v} {a : Prop} {b : Sort v} (h₁ : a) (h₂ : ¬a) : b -/
#guard_msgs in
#check absurd

/-! ## 05-03: `x ≠ y` is `Ne x y`, defined as `¬(x = y)`; two core lemmas the math examples use -/

/--
info: @[reducible] def Ne.{u} : {α : Sort u} → α → α → Prop :=
fun {α} a b => ¬a = b
-/
#guard_msgs in
#print Ne

/-- info: Int.lt_trichotomy (a b : Int) : a < b ∨ a = b ∨ b < a -/
#guard_msgs in
#check Int.lt_trichotomy

/-- info: Nat.dvd_add {a b c : Nat} (h₁ : a ∣ b) (h₂ : a ∣ c) : a ∣ b + c -/
#guard_msgs in
#check Nat.dvd_add

/-! ## 05-04: `↔` is a structure holding two implications -/

/--
info: structure Iff (a b : Prop) : Prop
number of parameters: 2
fields:
  Iff.mp : a → b
  Iff.mpr : b → a
constructor:
  Iff.intro {a b : Prop} (mp : a → b) (mpr : b → a) : a ↔ b
-/
#guard_msgs in
#print Iff

/-- info: Iff.intro {a b : Prop} (mp : a → b) (mpr : b → a) : a ↔ b -/
#guard_msgs in
#check Iff.intro

/-- info: Iff.mp {a b : Prop} (self : a ↔ b) : a → b -/
#guard_msgs in
#check Iff.mp

/-- info: Iff.mpr {a b : Prop} (self : a ↔ b) : b → a -/
#guard_msgs in
#check Iff.mpr

/-! ## 05-06: the classical principles, and the contrapositive -/

/-- info: Classical.em (p : Prop) : p ∨ ¬p -/
#guard_msgs in
#check Classical.em

/-- info: Classical.byContradiction {p : Prop} (h : ¬p → False) : p -/
#guard_msgs in
#check Classical.byContradiction

/-- info: mt {a b : Prop} (h₁ : a → b) (h₂ : ¬b) : ¬a -/
#guard_msgs in
#check mt

/-- info: Classical.propDecidable (a : Prop) : Decidable a -/
#guard_msgs in
#check Classical.propDecidable

end PrintConnectives
