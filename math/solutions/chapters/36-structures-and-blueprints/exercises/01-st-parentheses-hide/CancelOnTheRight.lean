-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# CancelOnTheRight
Read-the-state item 36-01-st. A teammate's proof, `demos/ParenthesesHide.lean`, rewrites with the
inverse law and stops on its first line. The statement is copied here; you write the rewrites
that work.
-/
namespace CancelOnTheRight

/-- A group: a multiplication, a one and an inverse (borrowed from Lean's classes `Mul`, `One`
and `Inv`, so that `*`, `1` and `⁻¹` work), and four laws, each a field whose value is a proof. -/
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-- Multiplying `b` on the right by `a⁻¹`, then by `a`, gives `b` back. -/
theorem cancel_on_right {G : Type} [MyGroup G] (a b : G) : b * a⁻¹ * a = b := by
  -- >>> GAP g1 (read-state): the teammate's rewrite, with the step it was missing put first.
  rw [MyGroup.mul_assoc, MyGroup.inv_mul_cancel, MyGroup.mul_one]
  -- <<< GAP g1

end CancelOnTheRight
