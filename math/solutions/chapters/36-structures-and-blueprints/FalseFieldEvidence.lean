-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral

/-!
# FalseFieldEvidence
Maintainer evidence for the protected answers of 36-03-st. Not a learner file. Answers 1 and 2:
the `map_mul'` field of `twice` (demos/NotAHom) is a false proposition, while `map_one'` holds.
Answer 3: on the quarter turns `Rot` (the chapter's canonical copy), squaring respects products.
-/
namespace FalseFieldEvidence

open DihedralGroup

/-! ## Answers 1 and 2: the refused field is false, the other field holds -/

example : ¬ ∀ x y : DihedralGroup 4, x * y * (x * y) = x * x * (y * y) := by decide

example : (1 : DihedralGroup 4) * 1 = 1 := by decide

/-! ## Answer 3: squaring respects products on the rotations -/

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

example (a b : Rot) :
    Rot.mul (Rot.mul a b) (Rot.mul a b) = Rot.mul (Rot.mul a a) (Rot.mul b b) := by
  cases a <;> cases b <;> rfl

/-- The reason: any two rotations commute. -/
example (a b : Rot) : Rot.mul a b = Rot.mul b a := by
  cases a <;> cases b <;> rfl

end FalseFieldEvidence
