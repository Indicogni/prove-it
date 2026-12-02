-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# MissingAxioms
Lesson 36-01: a teammate makes `Bool` a group under "exclusive or" and gives only the operations:
`xor` as the multiplication, `false` as the one, and each value as its own inverse. The four laws
are left out. Does Lean accept the instance? Read the message before you read the lesson.
-/
namespace MissingAxioms

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

instance : MyGroup Bool where
  mul := xor
  one := false
  inv := id

end MissingAxioms
