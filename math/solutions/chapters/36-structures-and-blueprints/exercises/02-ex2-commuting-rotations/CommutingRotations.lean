-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs
import Mathlib.Tactic.Group

/-!
# CommutingRotations
Core exercise for lesson 36-02. Mathlib proved, once for every group, how the inverse of a product
comes out: `(a * b)⁻¹ = b⁻¹ * a⁻¹`, with the order reversed. For rotations of a square the order
should not matter. What fact about rotations does it take to say so, and where do you state it?
-/
namespace CommutingRotations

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

end Rot

/-- Associativity of `Rot.mul`, checked on every triple of rotations. -/
theorem rot_mul_assoc (a b c : Rot) :
    Rot.mul (Rot.mul a b) c = Rot.mul a (Rot.mul b c) := by
  cases a <;> cases b <;> cases c <;> rfl

/-- `r0` changes nothing when it comes first. -/
theorem rot_one_mul (a : Rot) : Rot.mul Rot.r0 a = a := by
  cases a <;> rfl

/-- `r0` changes nothing when it comes second. -/
theorem rot_mul_one (a : Rot) : Rot.mul a Rot.r0 = a := by
  cases a <;> rfl

/-- `Rot.inv a`, done after `a`, brings the square back. -/
theorem rot_inv_mul_cancel (a : Rot) : Rot.mul (Rot.inv a) a = Rot.r0 := by
  cases a <;> rfl

/-- `Rot` as a group in Mathlib's sense: three operations, then the four laws proved above. -/
instance : Group Rot where
  mul := Rot.mul
  one := Rot.r0
  inv := Rot.inv
  mul_assoc := rot_mul_assoc
  one_mul := rot_one_mul
  mul_one := rot_mul_one
  inv_mul_cancel := rot_inv_mul_cancel

-- >>> GAP helpers (core): state and prove `rot_mul_comm` here, as the README describes.
/-- Any two rotations commute. -/
theorem rot_mul_comm (a b : Rot) : a * b = b * a := by
  cases a <;> cases b <;> rfl
-- <<< GAP helpers

/-- For rotations, the inverse of a product is the product of the inverses, in the same order. -/
theorem rot_inv_mul_distrib (a b : Rot) : (a * b)⁻¹ = a⁻¹ * b⁻¹ := by
  -- >>> GAP g1 (core): reverse the order with Mathlib's lemma, then put it back with yours.
  rw [mul_inv_rev, rot_mul_comm]
  -- <<< GAP g1

end CommutingRotations
