-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.Algebra.Group.Subgroup.Ker

/-!
# HalfTurns
Lesson 36-04: two subgroups of the square's symmetries. One is built by hand from a set of moves
and three closure proofs; the other is the kernel of a homomorphism from lesson 36-03. Which one
asks you for proofs, and why does the other not?
-/
namespace HalfTurns

open DihedralGroup

/-- The half turns of the square, `r 0` and `r 2`, as a subgroup: a set of moves, and a proof for
each way the group's operations could lead out of the set. -/
def halfTurns : Subgroup (DihedralGroup 4) where
  carrier := {g | g = r 0 ∨ g = r 2}
  mul_mem' := by
    intro a b
    show (a = r 0 ∨ a = r 2) → (b = r 0 ∨ b = r 2) → (a * b = r 0 ∨ a * b = r 2)
    revert a b
    decide
  one_mem' := by
    show (1 : DihedralGroup 4) = r 0 ∨ (1 : DihedralGroup 4) = r 2
    decide
  inv_mem' := by
    intro x
    show (x = r 0 ∨ x = r 2) → (x⁻¹ = r 0 ∨ x⁻¹ = r 2)
    revert x
    decide

/-- `1` for a rotation, `-1` for a flip. -/
def isFlip : DihedralGroup 4 →* ℤˣ where
  toFun
    | r _ => 1
    | sr _ => -1
  map_one' := rfl
  map_mul' := by decide

/-- The rotations, as the kernel of the flip detector. No closure proof appears here: where did
they go? -/
def rotations : Subgroup (DihedralGroup 4) := isFlip.ker

/-- The left coset of a move `g`: `g` times each half turn. Here for `r 1`, `sr 0` and `sr 1`. -/
theorem cosets_of_halfTurns :
    (r 1 * r 0 = (r 1 : DihedralGroup 4) ∧ r 1 * r 2 = (r 3 : DihedralGroup 4)) ∧
    (sr 0 * r 0 = (sr 0 : DihedralGroup 4) ∧ sr 0 * r 2 = (sr 2 : DihedralGroup 4)) ∧
    (sr 1 * r 0 = (sr 1 : DihedralGroup 4) ∧ sr 1 * r 2 = (sr 3 : DihedralGroup 4)) := by
  decide

/-- Two moves lie in the same left coset of `halfTurns` exactly when `a⁻¹ * b` is a half turn.
Is that true for every pair of moves of the square? -/
theorem same_coset_iff :
    ∀ a b : DihedralGroup 4, (a⁻¹ * b = r 0 ∨ a⁻¹ * b = r 2) ↔
      (b = a * r 0 ∨ b = a * r 2) := by
  decide

end HalfTurns
