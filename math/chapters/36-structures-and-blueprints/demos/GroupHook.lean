-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib.Algebra.Group.Defs

/-!
# GroupHook
The chapter 36 hook: a group written by hand as a class (a multiplication, a one, an inverse and
four laws), and a first theorem proved from the laws alone: a left identity is the identity.
Read-only, because the class uses `extends`, which 36-02 explains. Shown in the chapter README and
in `:::preview` folds only.
-/
namespace GroupHook

class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

theorem one_unique {G : Type} [MyGroup G] (e : G) (h : ∀ a : G, e * a = a) : e = 1 := by
  calc e = e * 1 := (MyGroup.mul_one e).symm
    _ = 1 := h 1

end GroupHook
