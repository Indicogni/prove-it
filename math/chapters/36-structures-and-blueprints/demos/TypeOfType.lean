-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# TypeOfType
Lesson 36-01: `MyGroup` takes a type `G : Type` and returns a type, `MyGroup G`. Can it take
`Type` itself, the collection of all types? Compare the message for `MyGroup Type` with what Lean
says about Mathlib's `Group`, which is declared for `G : Type*`.
-/
namespace TypeOfType

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-- info: TypeOfType.MyGroup (G : Type) : Type -/
#guard_msgs in
#check MyGroup

/-- info: Type : Type 1 -/
#guard_msgs in
#check Type

/--
error: Application type mismatch: The argument
  Type
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  MyGroup Type
---
info: MyGroup sorry : Type
-/
#guard_msgs in
#check MyGroup Type

/-- info: Group.{u_2} (G : Type u_2) : Type u_2 -/
#guard_msgs in
#check Group

/-- info: Group Type : Type 1 -/
#guard_msgs in
#check Group Type

end TypeOfType
