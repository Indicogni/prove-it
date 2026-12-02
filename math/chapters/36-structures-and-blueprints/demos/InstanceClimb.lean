-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs

/-!
# InstanceClimb
Lesson 36-02: the four rotations of a square, `Rot`, become a group in Mathlib's sense through one
`instance`. Nobody writes an instance of `Monoid Rot`. Ask Lean for one anyway, with the search
traced: which instances does it try, and in which direction does it climb Mathlib's hierarchy?
-/
namespace InstanceClimb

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

instance : Group Rot where
  mul := Rot.mul
  one := Rot.r0
  inv := Rot.inv
  mul_assoc := by
    intro a b c
    cases a <;> cases b <;> cases c <;> rfl
  one_mul := by
    intro a
    cases a <;> rfl
  mul_one := by
    intro a
    cases a <;> rfl
  inv_mul_cancel := by
    intro a
    cases a <;> rfl

/--
info: instGroupRot.toMonoid
---
trace: [Meta.synthInstance] ✅️ Monoid Rot
  [Meta.synthInstance] ✅️ new goal Monoid Rot
    [Meta.synthInstance.instances] #[@LeftCancelMonoid.toMonoid, @RightCancelMonoid.toMonoid, @CommMonoid.toMonoid, @DivInvMonoid.toMonoid]
  [Meta.synthInstance.apply] ✅️ apply @DivInvMonoid.toMonoid to Monoid Rot
    [Meta.synthInstance.tryResolve] ✅️ Monoid Rot ≟ Monoid Rot
    [Meta.synthInstance] ✅️ new goal DivInvMonoid Rot
      [Meta.synthInstance.instances] #[@DivInvOneMonoid.toDivInvMonoid, @DivisionMonoid.toDivInvMonoid, @Group.toDivInvMonoid]
  [Meta.synthInstance.apply] ✅️ apply @Group.toDivInvMonoid to DivInvMonoid Rot
    [Meta.synthInstance.tryResolve] ✅️ DivInvMonoid Rot ≟ DivInvMonoid Rot
    [Meta.synthInstance] ✅️ new goal Group Rot
      [Meta.synthInstance.instances] #[@CommGroup.toGroup, instGroupRot]
  [Meta.synthInstance.apply] ✅️ apply instGroupRot to Group Rot
    [Meta.synthInstance.tryResolve] ✅️ Group Rot ≟ Group Rot
    [Meta.synthInstance.answer] ✅️ Group Rot
  [Meta.synthInstance.resume] ✅️ propagating Group Rot to subgoal Group Rot of DivInvMonoid Rot
    [Meta.synthInstance.resume] size: 1
    [Meta.synthInstance.answer] ✅️ DivInvMonoid Rot
  [Meta.synthInstance.resume] ✅️ propagating DivInvMonoid Rot to subgoal DivInvMonoid Rot of Monoid Rot
    [Meta.synthInstance.resume] size: 2
    [Meta.synthInstance.answer] ✅️ Monoid Rot
  [Meta.synthInstance] result instGroupRot.toMonoid
-/
#guard_msgs (whitespace := lax) in
set_option trace.Meta.synthInstance true in
#synth Monoid Rot

end InstanceClimb
