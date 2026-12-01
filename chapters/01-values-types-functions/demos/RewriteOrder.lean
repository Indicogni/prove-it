-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RewriteOrder
Lesson 01-01: evaluation as rewriting. `double (1 + 2)` can be computed by doing the sum first,
or by unfolding `double` first. Do the two orders reach the same value? Each `example … := rfl`
line asks Lean to confirm that two neighbouring frames are the same value. The file leaves out
how compiled code runs on a processor.
-/
namespace RewriteOrder

/-- `double n` is `n + n`. Lesson 01-03 shows how to write a definition like this one. -/
def double (n : Nat) : Nat := n + n

/-- info: 6 -/
#guard_msgs in
#eval double (1 + 2)

-- Order 1: do the sum inside first, then unfold `double`.
example : double (1 + 2) = double 3 := rfl
example : double 3 = 3 + 3 := rfl
example : 3 + 3 = 6 := rfl

-- Order 2: unfold `double` first, then do the sums.
example : double (1 + 2) = (1 + 2) + (1 + 2) := rfl
example : (1 + 2) + (1 + 2) = 3 + 3 := rfl

-- The math example: Euler's polynomial n * n + n + 41 at n = 40, one operation at a time.
example : 40 * 40 + 40 + 41 = 1600 + 40 + 41 := rfl
example : 1600 + 40 + 41 = 1640 + 41 := rfl
example : 1640 + 41 = 1681 := rfl

/-- info: 1681 -/
#guard_msgs in
#eval 40 * 40 + 40 + 41

#eval double (1 + 2) -- @at doubleValue
#eval 40 * 40 + 40 + 41 -- @at eulerValue

end RewriteOrder
