-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AverageFrames
Lesson 01-03: calls rewritten one step at a time until each is a number: `average 4 7`, then
`twice double 5` and `twice (· + 3) 10`, where the first argument of `twice` is itself a function. Each
`example … := rfl` line asks Lean to confirm that two neighbouring frames are the same value.
Which steps replace a function by its body, and which are arithmetic? The file leaves out how
compiled code runs on a processor.
-/
namespace AverageFrames

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- Apply `f` two times: first to `x`, then to the result. -/
def twice (f : Nat → Nat) (x : Nat) : Nat := f (f x)

-- average 4 7: put 4 for a and 7 for b in the body, then compute.
example : average 4 7 = (4 + 7) / 2 := rfl
example : (4 + 7) / 2 = 11 / 2 := rfl
example : 11 / 2 = 5 := rfl

-- twice double 5: put double for f and 5 for x in the body, then do the inner call first.
example : twice double 5 = double (double 5) := rfl
example : double (double 5) = double (5 + 5) := rfl
example : double (5 + 5) = double 10 := rfl
example : double 10 = 10 + 10 := rfl
example : 10 + 10 = 20 := rfl

-- twice (· + 3) 10: put (· + 3) for f and 10 for x in the body, then apply the inner call first.
example : twice (· + 3) 10 = (· + 3) ((· + 3) 10) := rfl
example : (· + 3) ((· + 3) 10) = (· + 3) (10 + 3) := rfl
example : (· + 3) (10 + 3) = (· + 3) 13 := rfl
example : (· + 3) 13 = 13 + 3 := rfl
example : 13 + 3 = 16 := rfl

/-- info: 5 -/
#guard_msgs in
#eval average 4 7

/-- info: 20 -/
#guard_msgs in
#eval twice double 5

/-- info: 16 -/
#guard_msgs in
#eval twice (· + 3) 10

#eval average 4 7 -- @at avg47
#eval twice double 5 -- @at twiceDouble
#eval twice (· + 3) 10 -- @at addThree

end AverageFrames
