-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral

/-!
# SquareMoves
Lessons 36-00 and 36-02: Mathlib's `DihedralGroup 4` is the group of the eight symmetries of a
square. `r i` rotates by `i` quarter turns and `sr i` is one of the four flips. Lean multiplies
two moves in both orders and checks, over all pairs, whether the order of two moves ever matters.
-/
namespace SquareMoves

open DihedralGroup

/-- info: DihedralGroup.sr 3 -/
#guard_msgs in
#eval (r 1 * sr 0 : DihedralGroup 4)

/-- info: DihedralGroup.sr 1 -/
#guard_msgs in
#eval (sr 0 * r 1 : DihedralGroup 4)

#eval Fintype.card (DihedralGroup 4) -- @at moves

/-- `sr k` is "rotate by `k` quarter turns, then flip with `sr 0`". -/
theorem flip_after_turn (k : ZMod 4) : (sr k : DihedralGroup 4) = sr 0 * r k := by
  rw [sr_mul_r, zero_add]

theorem order_matters : ¬ ∀ a b : DihedralGroup 4, a * b = b * a := by
  decide

theorem eight_moves : Nat.card (DihedralGroup 4) = 8 :=
  DihedralGroup.nat_card

end SquareMoves
