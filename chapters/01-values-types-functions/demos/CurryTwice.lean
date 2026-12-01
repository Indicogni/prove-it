-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CurryTwice
Lesson 01-03: `twice f x` applies the function `f` to `x`, then applies `f` again to the result.
Its first argument is itself a function. What do these three calls give?
-/
namespace CurryTwice

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- The square of `n`. -/
def square (n : Nat) : Nat := n * n

/-- Apply `f` two times: first to `x`, then to the result. -/
def twice (f : Nat → Nat) (x : Nat) : Nat := f (f x)

/-- info: twice : (Nat → Nat) → Nat → Nat -/
#guard_msgs in
#check (twice)

/-- info: 16 -/
#guard_msgs in
#eval twice (· + 3) 10

/-- info: 20 -/
#guard_msgs in
#eval twice double 5

/-- info: 81 -/
#guard_msgs in
#eval twice square 3

#eval twice (· + 3) 10 -- @at addThree
#eval twice square 3 -- @at squareTwice

end CurryTwice
