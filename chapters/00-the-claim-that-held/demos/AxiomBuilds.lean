-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# AxiomBuilds
Lesson 00-04: the claim without the assumption again, the one with counterexamples. This time
the file declares a new basic principle with `axiom`, and the theorem uses it. Check the file:
does any error or warning appear? Then read the last command's output. Read-only.
-/
namespace AxiomBuilds

/-- Force `x` into the range from `lo` to `hi`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- A new basic principle, declared without proof: the unguarded claim itself. -/
axiom clamp_never_above : ∀ lo hi x : Int, clamp lo hi x ≤ hi

/-- The unguarded claim, "proved" from the declared principle. -/
theorem clamp_le_hi (lo hi x : Int) : clamp lo hi x ≤ hi :=
  clamp_never_above lo hi x

/-- info: 'AxiomBuilds.clamp_le_hi' depends on axioms: [clamp_never_above] -/
#guard_msgs in
#print axioms clamp_le_hi

end AxiomBuilds
