-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PrintSubtype
Lesson 21-02. What is a value of `{n : Nat // n < 65536}` made of? `#print` shows how Lean defines
the type behind the braces, and the `#check` cards show the two ways to take a value apart.
-/
namespace PrintSubtype

/--
info: structure Subtype.{u} {α : Sort u} (p : α → Prop) : Sort (max 1 u)
number of parameters: 2
fields:
  Subtype.val : α
  Subtype.property : p self.val
constructor:
  Subtype.mk.{u} {α : Sort u} {p : α → Prop} (val : α) (property : p val) : Subtype p
-/
#guard_msgs in
#print Subtype

/-- info: Subtype.val.{u} {α : Sort u} {p : α → Prop} (self : Subtype p) : α -/
#guard_msgs in
#check Subtype.val

/-- info: Subtype.property.{u} {α : Sort u} {p : α → Prop} (self : Subtype p) : p self.val -/
#guard_msgs in
#check Subtype.property

/-- info: { n // n < 65536 } : Type -/
#guard_msgs in
#check {n : Nat // n < 65536}

end PrintSubtype
