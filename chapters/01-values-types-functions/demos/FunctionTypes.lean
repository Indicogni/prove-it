-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FunctionTypes
Lesson 01-03: three definitions and what `#check` says about them. How does Lean write the type
of a function of one argument? Of two arguments? What is `average 4`, with one argument missing?
-/
namespace FunctionTypes

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- The square of `n`. -/
def square (n : Nat) : Nat := n * n

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- info: FunctionTypes.double (n : Nat) : Nat -/
#guard_msgs in
#check double

/-- info: double : Nat → Nat -/
#guard_msgs in
#check (double)

/-- info: FunctionTypes.average (a b : Nat) : Nat -/
#guard_msgs in
#check average

/-- info: average : Nat → Nat → Nat -/
#guard_msgs in
#check (average)

/-- info: average 4 : Nat → Nat -/
#guard_msgs in
#check average 4

/-- info: 5 -/
#guard_msgs in
#eval average 4 7

/-- info: fun x => x * x : Nat → Nat -/
#guard_msgs in
#check fun (x : Nat) => x * x

/-- info: 49 -/
#guard_msgs in
#eval (fun (x : Nat) => x * x) 7

/-- info: fun x => x + 1 : Nat → Nat -/
#guard_msgs in
#check (· + 1)

/-- info: 42 -/
#guard_msgs in
#eval (· + 1) 41

#eval average 4 7 -- @at average47
#eval square 12 -- @at square12

end FunctionTypes
