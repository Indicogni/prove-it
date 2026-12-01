-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Functions
Lesson 01-03: definitions and the lines that use them. Before you put the cursor at the end
of a line, write down what you expect Lean to show there: a number, a type, or an error.
The file leaves out functions that take other types than `Nat`; lesson 01-04 adds them.
-/
namespace Functions

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- The square of `n`. -/
def square (n : Nat) : Nat := n * n

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- The distance between `a` and `b`: the larger minus the smaller. -/
def absDiff (a b : Nat) : Nat := if a < b then b - a else a - b

/-- Apply `f` two times: first to `x`, then to the result. -/
def twice (f : Nat → Nat) (x : Nat) : Nat := f (f x)

/-- Euler's polynomial from chapter 00: `n * n + n + 41`. -/
def euler (n : Nat) : Nat := n * n + n + 41

-- Two arguments, each after a space.
#eval average 4 7 -- @at avg

-- One argument only. What kind of thing is left?
#check average 4 -- @at avgOne

-- A function given to a function.
#eval twice double 5 -- @at twiceDouble

-- The same two numbers, with `if` and without it.
#eval absDiff 3 7 -- @at absDiff37
#eval 3 - 7 -- @at sub37

-- A function written on the spot, with `fun`.
#eval (fun x => x * x) 7 -- @at funSquare

-- Squaring twice.
#eval twice square 3 -- @at twiceSquare

-- Euler's polynomial at 40, as a function call.
#eval euler 40 -- @at euler40

/-- Four times `n`: `twice` given only its first argument is a function waiting for the number. -/
def quadruple : Nat → Nat := twice double

-- A definition with no parameter of its own, whose value is a function.
#eval quadruple 3 -- @at quadruple

end Functions
