-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.SpecificGroups.Dihedral

/-!
# SquaringPair
Lesson 36-03: one pair of moves on which "do the move twice" fails to respect the product: a
quarter turn `r 1` and the flip `sr 0`. Lean computes both sides, `(g * h) * (g * h)` and
`(g * g) * (h * h)`. Are they the same move?
-/
namespace SquaringPair

open DihedralGroup

/-- info: DihedralGroup.r 0 -/
#guard_msgs in
#eval ((r 1 * sr 0) * (r 1 * sr 0) : DihedralGroup 4)

/-- info: DihedralGroup.r 2 -/
#guard_msgs in
#eval ((r 1 * r 1) * (sr 0 * sr 0) : DihedralGroup 4)

theorem squaring_breaks :
    ((r 1 * sr 0) * (r 1 * sr 0) : DihedralGroup 4) ≠ (r 1 * r 1) * (sr 0 * sr 0) := by
  decide

end SquaringPair
