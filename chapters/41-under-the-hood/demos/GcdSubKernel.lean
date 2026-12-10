-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# GcdSubKernel
Lesson 41-04, deeper fold. Read, do not write yet: `rfl` failed on `gcdSub 0 6 = 6`
(`GcdSubZeroStuck.lean`). `decide +kernel` hands the whole computation to the kernel instead of
the elaborator. Does the kernel compute the same fact, and which axioms does the proof use?
-/
namespace GcdSubKernel

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

theorem gcdSub_zero_six : gcdSub 0 6 = 6 := by
  decide +kernel

/-- info: 'GcdSubKernel.gcdSub_zero_six' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms gcdSub_zero_six

end GcdSubKernel
