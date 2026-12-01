-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DoubleTests
Lesson 01-05: three tests written as theorems. Each states a fact about one input, and one step
after `by` proves it. Put the cursor at the end of each step: what does Lean show before it, and
what is left after it?
-/
namespace DoubleTests

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- `sumTo n` is 0 + 1 + … + n. Chapter 02 teaches this way of writing a definition: one line
for 0, and one line for each number after it, which uses the line before. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- A test of `double` at the input 3. -/
theorem double_three : double 3 = 6 := by
  decide -- @at t1

/-- A test of `sumTo` at the input 4. -/
theorem sumTo_four : sumTo 4 = 10 := by
  rfl -- @at t2

/-- A test that is not an equation. -/
theorem three_lt : 3 < sumTo 3 := by
  decide -- @at t3

end DoubleTests
