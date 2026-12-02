-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral
import Mathlib.Algebra.Group.Subgroup.Ker

/-!
# DetectorRepeats
Core for lesson 36-03. The flip detector sends eight moves to two values, so some values repeat.
Can you show it is not injective without comparing pairs of moves, from one element of its kernel?
State the helper first, then use it.
-/
namespace DetectorRepeats

open DihedralGroup

/-- `1` for a rotation, `-1` for a flip. -/
def isFlip : DihedralGroup 4 →* ℤˣ where
  toFun
    | r _ => 1
    | sr _ => -1
  map_one' := rfl
  map_mul' := by decide

-- >>> GAP helpers (core): state and prove `kernel_has_turn` here, as the README describes.
-- <<< GAP helpers

/-- The flip detector is not injective: two different moves get the same value. -/
theorem not_injective : ¬ Function.Injective isFlip := by
  -- >>> GAP g1 (core): use your helper and the library's injectivity test for homomorphisms.
  sorry -- GAP
  -- <<< GAP g1

end DetectorRepeats
