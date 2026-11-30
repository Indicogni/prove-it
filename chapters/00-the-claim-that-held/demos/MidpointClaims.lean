-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# MidpointClaims
Lesson 00-03 practice: four everyday claims about the midpoint of two integers, each
with the same two-step proof attempt. Three attempts close; one fails, and Lean's message
describes the inputs where that claim is false. The sidecar `MidpointClaims.check.toml` expects
the failure. Read-only: the tactics here are taught from chapter 07 on.
-/
namespace MidpointClaims

/-- The midpoint of `lo` and `hi`, rounded down (floor) to an integer. -/
def midpoint (lo hi : Int) : Int := (lo + hi) / 2

/-- Claim 1: if `lo ≤ hi`, the midpoint is at least `lo`. -/
theorem claim1 (lo hi : Int) (h : lo ≤ hi) : lo ≤ midpoint lo hi := by
  unfold midpoint -- @at a1
  omega -- @at a2

/-- Claim 2: if `lo ≤ hi`, the midpoint is at most `hi`. -/
theorem claim2 (lo hi : Int) (h : lo ≤ hi) : midpoint lo hi ≤ hi := by
  unfold midpoint -- @at b1
  omega -- @at b2

/-- Claim 3: if `lo < hi`, the midpoint is below `hi`. -/
theorem claim3 (lo hi : Int) (h : lo < hi) : midpoint lo hi < hi := by
  unfold midpoint -- @at c1
  omega -- @at c2

/-- Claim 4: if `lo < hi`, the midpoint is above `lo`. -/
theorem claim4 (lo hi : Int) (h : lo < hi) : lo < midpoint lo hi := by
  unfold midpoint -- @at d1
  omega -- @at d2

-- Rounding down for a negative sum: the midpoint of -3 and 0.
#eval midpoint (-3) 0 -- @at negative

-- The largest signed 64-bit integer, from Lean's fixed-width type Int64.
#eval Int64.maxValue.toInt -- @at max64

-- Lean's Int has no size limit: one past the largest signed 64-bit integer.
#eval (Int64.maxValue.toInt + 1 : Int) -- @at big

-- Lean's fixed-width Int64 wraps around instead.
#eval (Int64.maxValue + 1 : Int64) -- @at wrap

end MidpointClaims
