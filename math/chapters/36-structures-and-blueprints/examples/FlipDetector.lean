-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.Algebra.Group.Subgroup.Ker

/-!
# FlipDetector
Lesson 36-03: a map from the eight symmetries of a square to the two numbers `1` and `-1`, which
says whether a move flips the square over. Lean accepts it as a homomorphism only with a proof
that it respects every product. Which moves does it send to `1`, and how does a proof find all of
them without listing pairs by hand?
-/
namespace FlipDetector

open DihedralGroup

/-- `1` for a rotation, `-1` for a flip. -/
def isFlip : DihedralGroup 4 →* ℤˣ where
  toFun
    | r _ => 1
    | sr _ => -1
  map_one' := rfl
  map_mul' := by decide

-- Where does the kernel of `isFlip` live?
/-- info: isFlip.ker : Subgroup (DihedralGroup 4) -/
#guard_msgs in
#check isFlip.ker

/-- Which moves lie in the kernel? Membership becomes an equation, then a check of every move. -/
theorem ker_is_rotations : ∀ g : DihedralGroup 4, g ∈ isFlip.ker ↔ ∃ i, g = r i := by
  intro g -- @at k1
  rw [MonoidHom.mem_ker] -- @at k2
  revert g -- @at k3
  decide -- @at k4

end FlipDetector
