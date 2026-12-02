-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# ParenthesesHide
Lesson 36-01: `b * a⁻¹ * a = b` looks like one use of the inverse law away from done: the goal
contains `a⁻¹` next to `a`. The first step rewrites with that law. Where does Lean stop, and what
is the goal it was looking in?
-/
namespace ParenthesesHide

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

theorem cancel_on_right {G : Type} [MyGroup G] (a b : G) : b * a⁻¹ * a = b := by
  rw [MyGroup.inv_mul_cancel] -- @at p1

end ParenthesesHide
