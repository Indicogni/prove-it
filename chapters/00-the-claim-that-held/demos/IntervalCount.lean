-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# IntervalCount
Lessons 00-02 and 00-04, math half: `count m n` is meant to be the number of integers from
`m` to `n`, both ends included. The claim that it is always positive fails, and Lean's message
describes the inputs where it fails. With the hypothesis `m ≤ n` the same proof closes, and the
proved theorem still says nothing about `count 7 3`. The sidecar `IntervalCount.check.toml`
expects the failure. Read-only: the tactics here are taught from chapter 07 on.
-/
namespace IntervalCount

/-- The number of integers from `m` to `n`, both ends included, when `m ≤ n`. -/
def count (m n : Int) : Int := n - m + 1

/-- The claim, for every `m` and `n`: the count is positive. -/
theorem count_pos (m n : Int) : 0 < count m n := by
  unfold count -- @at u1
  omega -- @at u2

/-- The same claim for `m ≤ n` only, with the same two steps. -/
theorem count_pos_of_le (m n : Int) (h : m ≤ n) : 0 < count m n := by
  unfold count -- @at g1
  omega -- @at g2

-- From 3 to 7, and from 7 to 3.
#eval count 3 7 -- @at forward
#eval count 7 3 -- @at backward

end IntervalCount
