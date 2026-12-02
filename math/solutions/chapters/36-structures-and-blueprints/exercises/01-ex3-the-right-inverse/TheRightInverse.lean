-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# TheRightInverse
Stretch item for lesson 36-01. `MyGroup` asks only that `a⁻¹ * a = 1`: the inverse undoes `a`
from the left. Does it also undo `a` from the right? And what is the inverse of a product? Prove
both from the four laws and the cancellation law the file supplies.
-/
namespace TheRightInverse

/-- A group: a multiplication, a one and an inverse (borrowed from Lean's classes `Mul`, `One`
and `Inv`, so that `*`, `1` and `⁻¹` work), and four laws, each a field whose value is a proof. -/
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-- Cancelling on the left, as in the lesson's worked file. -/
theorem mul_left_cancel {G : Type} [MyGroup G] (a b c : G) (h : a * b = a * c) : b = c := by
  rw [← MyGroup.one_mul b, ← MyGroup.one_mul c, ← MyGroup.inv_mul_cancel a]
  rw [MyGroup.mul_assoc, MyGroup.mul_assoc, h]

/-- The inverse also undoes `a` from the right. -/
theorem mul_inv_cancel {G : Type} [MyGroup G] (a : G) : a * a⁻¹ = 1 := by
  -- >>> GAP g1 (stretch): prove `a * a⁻¹ = 1` from the laws and `mul_left_cancel`.
  apply mul_left_cancel (a := a⁻¹)
  rw [← MyGroup.mul_assoc, MyGroup.inv_mul_cancel, MyGroup.one_mul, MyGroup.mul_one]
  -- <<< GAP g1

/-- The inverse of a product is the product of the inverses, in the other order. -/
theorem mul_inv_rev {G : Type} [MyGroup G] (a b : G) : (a * b)⁻¹ = b⁻¹ * a⁻¹ := by
  -- >>> GAP g2 (stretch): prove the rule for the inverse of a product.
  apply mul_left_cancel (a := a * b)
  rw [mul_inv_cancel, MyGroup.mul_assoc, ← MyGroup.mul_assoc b, mul_inv_cancel,
    MyGroup.one_mul, mul_inv_cancel]
  -- <<< GAP g2

end TheRightInverse
