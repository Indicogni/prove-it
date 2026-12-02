-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# RotMyGroup
Lesson 36-01: one concrete group, the four quarter turns of a square, made an instance of the
hand-written class. Each law is proved by checking every case. How many cases does
associativity have? The file leaves out the flips of the square (lesson 36-02 adds them).
-/
namespace RotMyGroup

/-- A group: a multiplication, a one and an inverse (borrowed from Lean's classes `Mul`, `One`
and `Inv`, so that `*`, `1` and `⁻¹` work), and four laws. Each law is a field whose value is a
proof. -/
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1

/-- If `e` acts like `1` on the left of every element, then `e` is `1`. Nothing here names a
particular group: `G` is any type with a `MyGroup` instance. -/
theorem one_unique {G : Type} [MyGroup G] (e : G) (h : ∀ a : G, e * a = a) : e = 1 := by
  calc e = e * 1 := (MyGroup.mul_one e).symm
    _ = 1 := h 1

/-- The four rotations of a square, by 0, 1, 2 or 3 quarter turns counterclockwise. -/
inductive Rot where
  | r0 | r1 | r2 | r3
  deriving DecidableEq

namespace Rot

/-- How many quarter turns a rotation makes. -/
def turns : Rot → Nat
  | r0 => 0
  | r1 => 1
  | r2 => 2
  | r3 => 3

/-- The rotation by `n` quarter turns: four quarter turns are a full turn. -/
def ofTurns (n : Nat) : Rot :=
  match n % 4 with
  | 0 => r0
  | 1 => r1
  | 2 => r2
  | _ => r3

/-- Rotate by `b`, then by `a`: the quarter turns add up. -/
def mul (a b : Rot) : Rot := ofTurns (a.turns + b.turns)

/-- The rotation that undoes `a`. -/
def inv (a : Rot) : Rot := ofTurns (4 - a.turns)

/-- Associativity of the quarter turns, checked on every triple of rotations. How many triples
are there? -/
theorem mul_assoc (a b c : Rot) : mul (mul a b) c = mul a (mul b c) := by
  cases a <;> cases b <;> cases c -- @at c1
  all_goals rfl -- @at c2

/-- The rotation by no turns, on the left, changes nothing. -/
theorem one_mul (a : Rot) : mul r0 a = a := by
  cases a <;> rfl

/-- The rotation by no turns, on the right, changes nothing. -/
theorem mul_one (a : Rot) : mul a r0 = a := by
  cases a <;> rfl

/-- Undoing a rotation after making it leaves the square where it started. -/
theorem inv_mul_cancel (a : Rot) : mul (inv a) a = r0 := by
  cases a <;> rfl

end Rot

/-- The quarter turns form a group: the operations are `Rot.mul`, `Rot.r0` and `Rot.inv`, and
each law is one of the theorems above. -/
instance : MyGroup Rot where
  mul := Rot.mul
  one := Rot.r0
  inv := Rot.inv
  mul_assoc := Rot.mul_assoc
  one_mul := Rot.one_mul
  mul_one := Rot.mul_one
  inv_mul_cancel := Rot.inv_mul_cancel

/-- `one_unique` at the quarter turns: proved once for every group, used here with no new work. -/
theorem rot_one_unique (e : Rot) (h : ∀ a : Rot, e * a = a) : e = 1 :=
  one_unique e h

end RotMyGroup
