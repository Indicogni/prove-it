-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CastAndHEq
Lesson 40-04. Two tools for comparing values whose types are equal but not the same: `cast`, which
moves a value along an equation between types, and `HEq`, an equality between values of two types.
Read each signature: what does each one ask for, and what does each one give back?
-/
namespace CastAndHEq

/-- info: @cast : {α β : Sort u_1} → α = β → α → β -/
#guard_msgs in
#check @cast

/--
info: @[implicit_reducible] def cast.{u} : {α β : Sort u} → α = β → α → β :=
fun {α β} h a => h ▸ a
-/
#guard_msgs in
#print cast

/-- info: @cast_eq : ∀ {α : Sort u_1} (h : α = α) (a : α), cast h a = a -/
#guard_msgs in
#check @cast_eq

/-- info: @HEq : {α : Sort u_1} → α → {β : Sort u_1} → β → Prop -/
#guard_msgs in
#check @HEq

/--
info: inductive HEq.{u} : {α : Sort u} → α → {β : Sort u} → β → Prop
number of parameters: 2
constructors:
HEq.refl : ∀ {α : Sort u} (a : α), a ≍ a
-/
#guard_msgs in
#print HEq

/-- info: @eq_of_heq : ∀ {α : Sort u_1} {a a' : α}, a ≍ a' → a = a' -/
#guard_msgs in
#check @eq_of_heq

/-- A cast along `rfl` changes nothing, and Lean sees it by computation. -/
theorem cast_rfl (n : Nat) : cast (rfl : Nat = Nat) n = n := rfl

end CastAndHEq
