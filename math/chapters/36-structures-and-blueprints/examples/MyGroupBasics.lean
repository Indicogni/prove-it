-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# MyGroupBasics
Lesson 36-01: a group written by hand as a class, and two theorems proved from its four laws
alone, for a type `G` about which nothing else is known. There is no element to compute with:
which law does each step use? The file says nothing about Mathlib's own `Group`.
-/
namespace MyGroupBasics

/-- A group: a multiplication, a one and an inverse (borrowed from Lean's classes `Mul`, `One`
and `Inv`, so that `*`, `1` and `⁻¹` work), and four laws. Each law is a field whose value is a
proof. -/
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-- Cancelling on the left: from `a * b = a * c`, conclude `b = c`. There is no division to
use. Which laws turn `b = c` into a goal that `h` can finish? -/
theorem mul_left_cancel {G : Type} [MyGroup G] (a b c : G) (h : a * b = a * c) : b = c := by
  rw [← MyGroup.one_mul b] -- @at s1
  rw [← MyGroup.one_mul c] -- @at s2
  rw [← MyGroup.inv_mul_cancel a] -- @at s3
  rw [MyGroup.mul_assoc] -- @at s4
  rw [MyGroup.mul_assoc] -- @at s5
  rw [h] -- @at s6

/-- If `e` acts like `1` on the left of every element, then `e` is `1`. Nothing here names a
particular group: `G` is any type with a `MyGroup` instance. -/
theorem one_unique {G : Type} [MyGroup G] (e : G) (h : ∀ a : G, e * a = a) : e = 1 := by
  calc e = e * 1 := (MyGroup.mul_one e).symm
    _ = 1 := h 1

end MyGroupBasics
