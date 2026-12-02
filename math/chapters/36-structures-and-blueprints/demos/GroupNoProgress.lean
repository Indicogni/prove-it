-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs
import Mathlib.Tactic.Group

/-!
# GroupNoProgress
Lesson 36-02: the `group` tactic proves identities in groups, such as `a * b * b⁻¹ = a`. Here it
is pointed at the same identity for the chapter's hand-made `MyGroup`, whose four laws are all in
scope. What does Lean report, and why?
-/
namespace GroupNoProgress

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

theorem cancel_right {G : Type} [MyGroup G] (a b : G) : a * b * b⁻¹ = a := by
  group

end GroupNoProgress
