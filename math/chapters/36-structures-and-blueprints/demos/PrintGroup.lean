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

/-! ## A parent stored whole, and parents flattened

`Group` stores its parent `DivInvMonoid` whole: the constructor takes `[toDivInvMonoid]`.
`Monoid` lists `Semigroup` and `MulOneClass` among its parents, but its constructor takes no field
of either type. Where did `mul_assoc` and `one_mul` go, and what must `Monoid.toSemigroup` do to
hand back a `Semigroup`? -/

/--
info: class Monoid.{u_2} (M : Type u_2) : Type u_2
number of parameters: 1
parents:
  Monoid.toOne : One M
  Monoid.toMul : Mul M
  Monoid.toSemigroup : Semigroup M
  Monoid.toMulOneClass : MulOneClass M
  Monoid.toNPow : NPow M
fields:
  One.one : M
  Mul.mul : M → M → M
  Semigroup.mul_assoc : ∀ (a b c : M), a * b * c = a * (b * c)
  MulOneClass.one_mul : ∀ (a : M), 1 * a = a
  MulOneClass.mul_one : ∀ (a : M), a * 1 = a
  NPow.npow : ℕ → M → M :=
    npowRecAuto
  Monoid.npow_zero : ∀ (x : M), x ^ 0 = 1 := by
    intros; rfl
  Monoid.npow_succ : ∀ (n : ℕ) (x : M), x ^ (n + 1) = x ^ n * x := by
    intros; rfl
constructor:
  Monoid.mk.{u_2} {M : Type u_2} [toOne : One M] [toMul : Mul M] (mul_assoc : ∀ (a b c : M), a * b * c = a * (b * c))
    (one_mul : ∀ (a : M), 1 * a = a) (mul_one : ∀ (a : M), a * 1 = a) [toNPow : NPow M]
    (npow_zero : ∀ (x : M), x ^ 0 = 1 := by intros; rfl)
    (npow_succ : ∀ (n : ℕ) (x : M), x ^ (n + 1) = x ^ n * x := by intros; rfl) : Monoid M
field notation resolution order:
  Monoid, One, Mul, Semigroup, MulOneClass, NPow, MulOne
-/
#guard_msgs (whitespace := lax) in
#print Monoid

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
