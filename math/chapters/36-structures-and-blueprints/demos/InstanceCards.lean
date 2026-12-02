-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Nat.Defs

/-!
# InstanceCards
Lesson 36-02: the library facts the lesson uses, with the types Lean prints. Read the braces and
the square brackets in each type: which arguments do you pass, and which does Lean find? Then
two uses that fail. What was Lean missing each time?
-/
namespace InstanceCards

/-- info: mul_inv_rev.{u_1} {G : Type u_1} [DivisionMonoid G] (a b : G) : (a * b)⁻¹ = b⁻¹ * a⁻¹ -/
#guard_msgs in
#check mul_inv_rev

/-- info: mul_inv_cancel_right.{u_1} {G : Type u_1} [Group G] (a b : G) : a * b * b⁻¹ = a -/
#guard_msgs in
#check mul_inv_cancel_right

/--
info: mul_inv_eq_iff_eq_mul.{u_3} {G : Type u_3} [Group G] {a b c : G} : a * b⁻¹ = c ↔ a = c * b
-/
#guard_msgs in
#check mul_inv_eq_iff_eq_mul

/-- Every Mathlib group is a `DivisionMonoid` too: Lean finds the instance by search. -/
example {G : Type} [Group G] : DivisionMonoid G :=
  inferInstance

/-- The chapter's hand-made group class, with its four laws. -/
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/--
error: failed to synthesize instance of type class
  DivisionMonoid G

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
example {G : Type} [MyGroup G] (a b : G) : (a * b)⁻¹ = b⁻¹ * a⁻¹ :=
  mul_inv_rev a b

/--
error: failed to synthesize instance of type class
  DivisionMonoid ?m.1

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check mul_inv_rev _ _

/-- An instance may supply its own power instead of the default. Which power does `Monoid ℕ`
supply? `rfl` checks the answer for every `n` and `m`. -/
theorem nat_npow_is_nat_pow (n m : ℕ) : Monoid.toNPow.npow m n = Nat.pow n m :=
  rfl

end InstanceCards
