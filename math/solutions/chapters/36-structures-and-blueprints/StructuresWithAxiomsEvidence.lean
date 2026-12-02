-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# StructuresWithAxiomsEvidence
Maintainer evidence for the protected answers of 36-01-st and the model answers of 36-01's
`EXPLAIN.md` files (lesson 36-01). Not a learner file. Checked by `./prove check` with
`StructuresWithAxiomsEvidence.check.toml`.
-/
namespace StructuresWithAxiomsEvidence

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-! ## 36-01-st -/

/-- `grouping`: `*` groups to the left, so `b * a⁻¹ * a` is the term `(b * a⁻¹) * a`. -/
example {G : Type} [MyGroup G] (a b : G) : b * a⁻¹ * a = (b * a⁻¹) * a := rfl

/-- `pattern`: the inverse law's left side, with its argument a hole, is `?a⁻¹ * ?a`. -/
example {G : Type} [MyGroup G] (a : G) : a⁻¹ * a = 1 := MyGroup.inv_mul_cancel a

/-- `first_law`: after `MyGroup.mul_assoc` the product `a⁻¹ * a` is a subterm, and the
teammate's rewrite goes through. -/
example {G : Type} [MyGroup G] (a b : G) : b * a⁻¹ * a = b := by
  rw [MyGroup.mul_assoc]
  show b * (a⁻¹ * a) = b
  rw [MyGroup.inv_mul_cancel, MyGroup.mul_one]

/-! ## 36-01-ex2: the lemma with the product the other way round is a different lemma -/

/-- "If `b * a = 1` then `b = a⁻¹`" is also true (left inverses are unique), but applied to
`MyGroup.inv_mul_cancel a` it gives only `a⁻¹ = a⁻¹`, which does not prove `inv_inv`. -/
theorem mul_left_cancel {G : Type} [MyGroup G] (a b c : G) (h : a * b = a * c) : b = c := by
  rw [← MyGroup.one_mul b, ← MyGroup.one_mul c, ← MyGroup.inv_mul_cancel a]
  rw [MyGroup.mul_assoc, MyGroup.mul_assoc, h]

theorem inv_unique_left {G : Type} [MyGroup G] {a b : G} (h : b * a = 1) : b = a⁻¹ := by
  have hr : a * a⁻¹ = 1 := by
    apply mul_left_cancel a⁻¹
    rw [← MyGroup.mul_assoc, MyGroup.inv_mul_cancel, MyGroup.one_mul, MyGroup.mul_one]
  calc b = b * 1 := (MyGroup.mul_one b).symm
    _ = b * (a * a⁻¹) := by rw [hr]
    _ = b * a * a⁻¹ := (MyGroup.mul_assoc b a a⁻¹).symm
    _ = a⁻¹ := by rw [h, MyGroup.one_mul]

/-- Applied to the inverse law, `inv_unique_left` says only `a⁻¹ = a⁻¹`. -/
example {G : Type} [MyGroup G] (a : G) : a⁻¹ = a⁻¹ := inv_unique_left (MyGroup.inv_mul_cancel a)

end StructuresWithAxiomsEvidence
