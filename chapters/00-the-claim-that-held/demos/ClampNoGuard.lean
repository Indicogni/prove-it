-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ClampNoGuard
Lesson 00-02: the claim that `clamp lo hi x` is never above `hi`, for every input, and a proof
attempt that splits on the branches of `clamp`. Step through it: which case does Lean fail to
close, and what does its message say about the inputs? Read-only: the tactics here are taught from chapter 07 on.
-/
namespace ClampNoGuard

/-- Force `x` into the range from `lo` to `hi`: below `lo` gives `lo`, above `hi` gives `hi`,
anything else is returned unchanged. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- The claim, for every input: the result is never above `hi`. -/
theorem clamp_le_hi (lo hi x : Int) : clamp lo hi x ≤ hi := by
  unfold clamp -- @at s1
  split -- @at s2
  · omega -- @at s3
  · split -- @at s4
    · omega -- @at s5
    · omega -- @at s6

end ClampNoGuard
