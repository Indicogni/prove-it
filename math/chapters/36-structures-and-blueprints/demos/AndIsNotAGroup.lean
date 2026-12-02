-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# AndIsNotAGroup
Lesson 36-01: a second teammate fills every field this time. The multiplication is "and" (`&&`),
the one is `true`, and each value is its own inverse. Every law is "proved" by `decide`, which
evaluates a statement about `Bool` on all its cases. Which field fails, and what does Lean say?
-/
namespace AndIsNotAGroup

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

instance : MyGroup Bool where
  mul := (· && ·)
  one := true
  inv := id
  mul_assoc := by decide
  one_mul := by decide
  mul_one := by decide
  inv_mul_cancel := by decide

end AndIsNotAGroup
