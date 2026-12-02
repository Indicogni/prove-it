-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.Algebra.Group.Subgroup.Ker
import Mathlib.Tactic.Abel

/-!
# RotationsInTheKernel
Warm-up for lesson 36-03. Two short proofs about homomorphisms. Is every rotation of the square in
the kernel of the flip detector, and how do you turn "is in the kernel" into something Lean can
compute? Then: does doubling respect addition in a group where `x + y = y + x`?
-/
namespace RotationsInTheKernel

open DihedralGroup

/-- `1` for a rotation, `-1` for a flip. -/
def isFlip : DihedralGroup 4 →* ℤˣ where
  toFun
    | r _ => 1
    | sr _ => -1
  map_one' := rfl
  map_mul' := by decide

/-- Every rotation of the square is in the kernel of the flip detector. -/
theorem rotation_in_ker (i : ZMod 4) : r i ∈ isFlip.ker := by
  -- >>> GAP g1 (warm-up): restate membership in the kernel as an equation, then compute.
  rw [MonoidHom.mem_ker]
  rfl
  -- <<< GAP g1

/-- Doubling respects addition: the double of a sum is the sum of the doubles. -/
theorem double_add (A : Type) [AddCommGroup A] (x y : A) :
    (x + y) + (x + y) = (x + x) + (y + y) := by
  -- >>> GAP g2 (warm-up): an identity of sums in an additive commutative group.
  abel
  -- <<< GAP g2

/-- `double_add` applied in the integers, an additive commutative group. -/
theorem double_add_witness : ((3 : ℤ) + 5) + (3 + 5) = (3 + 3) + (5 + 5) :=
  double_add ℤ 3 5

end RotationsInTheKernel
