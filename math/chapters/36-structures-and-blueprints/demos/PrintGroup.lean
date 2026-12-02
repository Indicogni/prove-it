-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# PrintGroup
Lesson 36-02: Mathlib's own `Group`, read from `#print`. Find the four laws of the chapter's
hand-made `MyGroup` among the fields. What are the other fields for, and where does the
`parents` line say they come from?
-/
namespace PrintGroup

/--
info: class Group.{u_2} (G : Type u_2) : Type u_2
number of parameters: 1
parents:
  Group.toDivInvMonoid : DivInvMonoid G
fields:
  One.one : G
  Mul.mul : G → G → G
  Semigroup.mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)
  MulOneClass.one_mul : ∀ (a : G), 1 * a = a
  MulOneClass.mul_one : ∀ (a : G), a * 1 = a
  NPow.npow : ℕ → G → G :=
    npowRecAuto
  Monoid.npow_zero : ∀ (x : G), x ^ 0 = 1 := by
    intros; rfl
  Monoid.npow_succ : ∀ (n : ℕ) (x : G), x ^ (n + 1) = x ^ n * x := by
    intros; rfl
  Inv.inv : G → G
  Div.div : G → G → G :=
    DivInvMonoid.div'
  ZPow.zpow : ℤ → G → G :=
    zpowRec
  DivInvMonoid.div_eq_mul_inv : ∀ (a b : G), a / b = a * b⁻¹ := by
    intros; rfl
  DivInvMonoid.zpow_zero' : ∀ (a : G), a ^ 0 = 1 := by
    intros; rfl
  DivInvMonoid.zpow_succ' : ∀ (n : ℕ) (a : G), a ^ ↑n.succ = a ^ ↑n * a := by
    intros; rfl
  DivInvMonoid.zpow_neg' : ∀ (n : ℕ) (a : G), a ^ Int.negSucc n = (a ^ ↑n.succ)⁻¹ := by
    intros; rfl
  Group.inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1
constructor:
  Group.mk.{u_2} {G : Type u_2} [toDivInvMonoid : DivInvMonoid G]
    (inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1) : Group G
field notation resolution order:
  Group, DivInvMonoid, Monoid, Inv, Div, ZPow, One, Mul, Semigroup, MulOneClass, NPow, MulOne
-/
#guard_msgs (whitespace := lax) in
#print Group

/-! ## The chain, one projection at a time

Each parent projection reads a poorer structure out of a richer one. Which class does each arrow
of the chain start from, and which does it end at? -/

/-- info: @CommGroup.toGroup : {G : Type u_1} → [self : CommGroup G] → Group G -/
#guard_msgs (whitespace := lax) in
#check @CommGroup.toGroup

/-- info: @Group.toDivInvMonoid : {G : Type u_1} → [self : Group G] → DivInvMonoid G -/
#guard_msgs (whitespace := lax) in
#check @Group.toDivInvMonoid

/-- info: @DivInvMonoid.toMonoid : {G : Type u_1} → [self : DivInvMonoid G] → Monoid G -/
#guard_msgs (whitespace := lax) in
#check @DivInvMonoid.toMonoid

/-- info: @Monoid.toSemigroup : {M : Type u_1} → [self : Monoid M] → Semigroup M -/
#guard_msgs (whitespace := lax) in
#check @Monoid.toSemigroup

/-- info: @Monoid.toMulOneClass : {M : Type u_1} → [self : Monoid M] → MulOneClass M -/
#guard_msgs (whitespace := lax) in
#check @Monoid.toMulOneClass

/-- info: @CommGroup.mul_comm : ∀ {G : Type u_1} [self : CommGroup G] (a b : G), a * b = b * a -/
#guard_msgs (whitespace := lax) in
#check @CommGroup.mul_comm

end PrintGroup
