-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Basic
import Mathlib.Tactic.Group

/-!
# RotGroup
Lesson 36-02: the four rotations of a square become a group in Mathlib's sense. The laws are
proved once, by cases, and handed to one `instance`. What does the instance buy: which of
Mathlib's lemmas and tactics now apply to rotations, and which still do not?
-/
namespace RotGroup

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

/-- Associativity of `Rot.mul`, checked on every triple of rotations. How many triples are there? -/
theorem rot_mul_assoc (a b c : Rot) :
    Rot.mul (Rot.mul a b) c = Rot.mul a (Rot.mul b c) := by
  cases a <;> cases b <;> cases c -- @at l1
  all_goals rfl

/-- `r0`, no turn at all, changes nothing when it comes first. -/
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

/-- Nobody wrote a division for `Rot`. Mathlib's `Group` supplies one, with a default. What is a
quarter turn divided by three quarter turns? -/
theorem rot_div : Rot.r1 / Rot.r3 = Rot.r2 :=
  rfl

/-- Mathlib proved `mul_inv_rev` once, for every group. What does it say about two rotations? -/
theorem rot_mul_inv_rev (a b : Rot) : (a * b)⁻¹ = b⁻¹ * a⁻¹ :=
  mul_inv_rev a b

/-- Turn by `a`, then by `b`, then undo `a`. Is the square where `b` alone puts it? Which tactics
can tell? -/
theorem rot_conj (a b : Rot) : a * b * a⁻¹ = b := by
  cases a <;> cases b <;> rfl -- @at c1

end RotGroup
