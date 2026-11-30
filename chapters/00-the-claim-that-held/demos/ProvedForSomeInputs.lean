-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ProvedForSomeInputs
Lesson 00-04: lesson 00-02's guarded theorem, proved, next to one evaluation of `clamp`. Read
the theorem's statement, then the evaluation: do they disagree? Read-only.
-/
namespace ProvedForSomeInputs

/-- Force `x` into the range from `lo` to `hi`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- Proved: for every input with `lo ≤ hi`, the result is never above `hi`. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  unfold clamp
  split
  · omega
  · split
    · omega
    · omega

-- An input outside the theorem's hypothesis.
#eval clamp 10 5 3 -- @at outside

/-- info: 'ProvedForSomeInputs.clamp_le_hi' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms clamp_le_hi

end ProvedForSomeInputs
