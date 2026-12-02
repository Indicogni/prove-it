-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# MissingBoundAttempt
A teammate's attempt, for the read-the-state item of lesson 33-04. Every cube leaves remainder 0, 1
or 8 on division by 9. The teammate records how the remainder of `n ^ 3` depends on the remainder
of `n`, names that remainder `r`, and asks `interval_cases` for one case per value of `r`. Read the
state after each line: what does `interval_cases` look for, and is it there?
-/
namespace MissingBoundAttempt

/-- error: interval_cases failed: could not find upper bound on r -/
#guard_msgs in
theorem cube_mod_nine (n : ℕ) : n ^ 3 % 9 = 0 ∨ n ^ 3 % 9 = 1 ∨ n ^ 3 % 9 = 8 := by
  have hp : n ^ 3 % 9 = (n % 9) ^ 3 % 9 := Nat.pow_mod n 3 9 -- @at m1
  set r := n % 9 with hr -- @at m2
  interval_cases r -- @at m3

end MissingBoundAttempt
