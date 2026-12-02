-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BytesWrap
Lesson 30-04, code lens: the two sides of the chapter's inequality, computed on bytes for one
pair of inputs, and then on natural numbers, where nothing wraps. Is the left side at most the
right side each time?
-/
namespace BytesWrap

#eval 2 * (1 : UInt8) * 200 -- @at e3

#eval (2 * (1 : UInt8) * 200, (1 : UInt8) ^ 2 + 200 ^ 2) -- @at e1

#eval (2 * (1 : ℕ) * 200, (1 : ℕ) ^ 2 + 200 ^ 2) -- @at e2

example : ¬ (2 * (1 : UInt8) * 200 ≤ 1 ^ 2 + 200 ^ 2) := by
  decide

-- `decide` on the same inequality with `a` and `b` left as variables, over the reals.
/--
error: Expected type must not contain free variables
  2 * a * b ≤ a ^ 2 + b ^ 2

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  decide

end BytesWrap
