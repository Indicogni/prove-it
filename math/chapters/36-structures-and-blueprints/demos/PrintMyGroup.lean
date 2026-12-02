-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# PrintMyGroup
Lesson 36-01: what Lean records for a class with axioms, read from `#print`. Look for the
operations and for the laws in the list of fields. Which of the fields hold data, and which hold
proofs?
-/
namespace PrintMyGroup

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/--
info: class PrintMyGroup.MyGroup (G : Type) : Type
number of parameters: 1
parents:
  PrintMyGroup.MyGroup.toMul : Mul G
  PrintMyGroup.MyGroup.toOne : One G
  PrintMyGroup.MyGroup.toInv : Inv G
fields:
  Mul.mul : G → G → G
  One.one : G
  Inv.inv : G → G
  PrintMyGroup.MyGroup.mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)
  PrintMyGroup.MyGroup.one_mul : ∀ (a : G), 1 * a = a
  PrintMyGroup.MyGroup.mul_one : ∀ (a : G), a * 1 = a
  PrintMyGroup.MyGroup.inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1
constructor:
  PrintMyGroup.MyGroup.mk {G : Type} [toMul : Mul G] [toOne : One G] [toInv : Inv G]
    (mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)) (one_mul : ∀ (a : G), 1 * a = a)
    (mul_one : ∀ (a : G), a * 1 = a) (inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1) : MyGroup G
field notation resolution order:
  PrintMyGroup.MyGroup, Mul, One, Inv
-/
#guard_msgs (whitespace := lax) in
#print MyGroup

/-- info: @MyGroup.mul_assoc : ∀ {G : Type} [self : MyGroup G] (a b c : G), a * b * c = a * (b * c) -/
#guard_msgs (whitespace := lax) in
#check @MyGroup.mul_assoc

end PrintMyGroup
