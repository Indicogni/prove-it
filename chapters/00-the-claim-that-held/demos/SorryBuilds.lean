-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# SorryBuilds
Lesson 00-04: a theorem whose proof is the single word `sorry`. Check the file, read every
message Lean prints, and decide whether the theorem is proved. Read-only.
-/
namespace SorryBuilds

/-- Force `x` into the range from `lo` to `hi`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- The unguarded claim, with `sorry` where the proof should be. -/
theorem clamp_le_hi (lo hi x : Int) : clamp lo hi x ≤ hi := by
  sorry

/-- info: 'SorryBuilds.clamp_le_hi' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms clamp_le_hi

end SorryBuilds
