-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# CancelOnTheLeft
Warm-up for lesson 36-01. In every group, multiplying `b` on the left by `a` and then by `a⁻¹`
gives `b` back. Prove it from the four laws of `MyGroup` alone: which law can act first, and on
which part of the goal?
-/
namespace CancelOnTheLeft

/-- A group: a multiplication, a one and an inverse (borrowed from Lean's classes `Mul`, `One`
and `Inv`, so that `*`, `1` and `⁻¹` work), and four laws, each a field whose value is a proof. -/
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-- Multiplying by `a`, then by its inverse, on the left, gives `b` back. -/
theorem inv_mul_cancel_left {G : Type} [MyGroup G] (a b : G) : a⁻¹ * (a * b) = b := by
  -- >>> GAP g1 (warm-up): prove `a⁻¹ * (a * b) = b` from the four laws.
  rw [← MyGroup.mul_assoc, MyGroup.inv_mul_cancel, MyGroup.one_mul]
  -- <<< GAP g1

end CancelOnTheLeft
