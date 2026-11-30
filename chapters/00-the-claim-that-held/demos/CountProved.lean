-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# CountProved
Lesson 00-04, math half: lesson 00-02's guarded claim about `count`, proved, next to one
evaluation of `count`. Read the theorem's statement, then the evaluation: do they disagree?
Read-only: the tactics here are taught from chapter 07 on.
-/
namespace CountProved

/-- The number of integers from `m` to `n`, both ends included, when `m ≤ n`. -/
def count (m n : Int) : Int := n - m + 1

/-- Proved: for every `m` and `n` with `m ≤ n`, the count is positive. -/
theorem count_pos_of_le (m n : Int) (h : m ≤ n) : 0 < count m n := by
  unfold count
  omega

-- An input outside the theorem's hypothesis.
#eval count 7 3 -- @at outside

end CountProved
