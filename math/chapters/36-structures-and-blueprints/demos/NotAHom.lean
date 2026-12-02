-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral

/-!
# NotAHom
Lesson 36-03: a teammate wants "do the move twice" as a homomorphism from the symmetries of a
square to themselves: `g` goes to `g * g`. A `MonoidHom` needs a proof that the map respects
multiplication, and the teammate hands that field to `decide`, which checks all pairs of the
eight symmetries. Does the map respect multiplication? Read the message.
-/
namespace NotAHom

open DihedralGroup

def twice : DihedralGroup 4 →* DihedralGroup 4 where
  toFun g := g * g
  map_one' := rfl
  map_mul' := by decide

end NotAHom
