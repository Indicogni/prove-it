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
/-- The kernel of the flip detector holds an element other than the identity. -/
theorem kernel_has_turn : ∃ g, g ∈ isFlip.ker ∧ g ≠ 1 := by
  refine ⟨r 1, ?_, ?_⟩
  · rw [MonoidHom.mem_ker]
    rfl
  · intro h
    cases h
-- <<< GAP helpers

/-- The flip detector is not injective: two different moves get the same value. -/
theorem not_injective : ¬ Function.Injective isFlip := by
  -- >>> GAP g1 (core): use your helper and the library's injectivity test for homomorphisms.
  rw [injective_iff_map_eq_one]
  intro h
  obtain ⟨g, hg, hne⟩ := kernel_has_turn
  rw [MonoidHom.mem_ker] at hg
  exact hne (h g hg)
  -- <<< GAP g1

end DetectorRepeats
