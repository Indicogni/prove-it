-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# InversesAreUnique
Core item for lesson 36-01. The laws of `MyGroup` say that `a⁻¹` undoes `a` from the left. Does
anything else undo `a`? State that answer as a lemma, prove it from the laws, and use it to show
that the inverse of `a⁻¹` is `a`.
-/
namespace InversesAreUnique

/-- A group: a multiplication, a one and an inverse (borrowed from Lean's classes `Mul`, `One`
and `Inv`, so that `*`, `1` and `⁻¹` work), and four laws, each a field whose value is a proof. -/
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

-- >>> GAP helpers (core): state and prove `inv_unique` here (the README says what it claims).
/-- If `b` undoes `a` from the right, then `b` is the inverse of `a`. -/
theorem inv_unique {G : Type} [MyGroup G] {a b : G} (h : a * b = 1) : b = a⁻¹ := by
  calc b = 1 * b := (MyGroup.one_mul b).symm
    _ = a⁻¹ * a * b := by rw [MyGroup.inv_mul_cancel]
    _ = a⁻¹ * (a * b) := MyGroup.mul_assoc a⁻¹ a b
    _ = a⁻¹ * 1 := by rw [h]
    _ = a⁻¹ := MyGroup.mul_one a⁻¹
-- <<< GAP helpers

/-- The inverse of the inverse of `a` is `a`. -/
theorem inv_inv {G : Type} [MyGroup G] (a : G) : a⁻¹⁻¹ = a := by
  -- >>> GAP g1 (core): prove `a⁻¹⁻¹ = a` with your lemma `inv_unique`.
  exact (inv_unique (MyGroup.inv_mul_cancel a)).symm
  -- <<< GAP g1

end InversesAreUnique
