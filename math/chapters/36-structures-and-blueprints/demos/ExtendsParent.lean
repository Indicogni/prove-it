-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# ExtendsParent
Lesson 36-02: a commutative group, written by hand on top of the chapter's `MyGroup` with
`extends`. What does `extends` add to the new class, and how does a commutative group hand over
its group part when a lemma about `MyGroup` needs one? Read both outputs.
-/
namespace ExtendsParent

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

class MyCommGroup (G : Type) extends MyGroup G where
  mul_comm : ∀ a b : G, a * b = b * a

/-- info: @MyCommGroup.toMyGroup : {G : Type} → [self : MyCommGroup G] → MyGroup G -/
#guard_msgs (whitespace := lax) in
#check @MyCommGroup.toMyGroup

/--
info: class ExtendsParent.MyCommGroup (G : Type) : Type
number of parameters: 1
parents:
  ExtendsParent.MyCommGroup.toMyGroup : MyGroup G
fields:
  Mul.mul : G → G → G
  One.one : G
  Inv.inv : G → G
  ExtendsParent.MyGroup.mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)
  ExtendsParent.MyGroup.one_mul : ∀ (a : G), 1 * a = a
  ExtendsParent.MyGroup.mul_one : ∀ (a : G), a * 1 = a
  ExtendsParent.MyGroup.inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1
  ExtendsParent.MyCommGroup.mul_comm : ∀ (a b : G), a * b = b * a
constructor:
  ExtendsParent.MyCommGroup.mk {G : Type} [toMyGroup : MyGroup G]
    (mul_comm : ∀ (a b : G), a * b = b * a) : MyCommGroup G
field notation resolution order:
  ExtendsParent.MyCommGroup, ExtendsParent.MyGroup, Mul, One, Inv
-/
#guard_msgs (whitespace := lax) in
#print MyCommGroup

/-- A law of every `MyGroup`, used for a commutative group: Lean finds the group part itself. -/
theorem one_mul_comm {G : Type} [MyCommGroup G] (a : G) : 1 * a = a * 1 := by
  rw [MyGroup.one_mul, MyGroup.mul_one]

end ExtendsParent
