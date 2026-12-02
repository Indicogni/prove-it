-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# XorGroup
Lesson 36-01: the teammate's instance from `demos/MissingAxioms.lean`, with the four law fields
filled in. Each law is a statement about `Bool`, which has two values, so `decide` can check it
on every case. Does Lean accept the instance now?
-/
namespace XorGroup

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

instance : MyGroup Bool where
  mul := xor
  one := false
  inv := id
  mul_assoc := by decide
  one_mul := by decide
  mul_one := by decide
  inv_mul_cancel := by decide

/-- info: true -/
#guard_msgs in
#eval (true * true : Bool) = 1

end XorGroup
