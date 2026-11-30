-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ClampGuarded
Lesson 00-02: the same claim with one hypothesis added, `h : lo ≤ hi`, and the same proof steps.
Step through it and compare each case with the attempt in `ClampNoGuard.lean`. Lesson 00-04
reads this theorem again. Read-only: the tactics here are taught from chapter 07 on.
-/
namespace ClampGuarded

/-- Force `x` into the range from `lo` to `hi`: below `lo` gives `lo`, above `hi` gives `hi`,
anything else is returned unchanged. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- The claim, for every input with `lo ≤ hi`: the result is never above `hi`. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  unfold clamp -- @at s1
  split -- @at s2
  · omega -- @at s3
  · split -- @at s4
    · omega -- @at s5
    · omega -- @at s6

end ClampGuarded
