-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FastLane
Lesson 01-00: the chapter's running definitions in one file, for readers who write proofs.
Change the input on any `#eval` line and Lean prints the new value beside it. The two theorems
at the end are tests: each one settles a single input. The file leaves out every statement about
all `n`; chapter 08 proves those.
-/
namespace FastLane

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- Euler's polynomial n² + n + 41, from chapter 00. -/
def euler (n : Nat) : Nat := n * n + n + 41

/-- The square of `n`. -/
def square (n : Nat) : Nat := n * n

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- Apply `f` two times, for values of any type `α`: first to `x`, then to the result. -/
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

/-- `sumTo n` is 0 + 1 + … + n. One line for 0, and one line for each number after it, which
uses the line before; chapter 02 teaches this way of writing a definition. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

/-- The closed form n(n + 1)/2 of the same sum. -/
def triangle (n : Nat) : Nat := n * (n + 1) / 2

-- Change an input and read the new value.
#eval double (1 + 2) -- @at double3
#eval euler 40 -- @at euler40
#eval square 12 -- @at square12
#eval average 4 7 -- @at average47
#eval twice square 3 -- @at fourth
#eval sumTo 4 -- @at sum4
#eval triangle 4 -- @at tri4
#eval Nat.gcd 12 18 -- @at gcd

-- The same subtraction and division on two kinds of number. Try other numbers.
#eval (5 : Nat) - 7 -- @at natSub
#eval (5 : Int) - 7 -- @at intSub
#eval (7 : Nat) / 2 -- @at natDiv

-- `#check` prints a type instead of a value.
#check (average)
#check average 4

-- Two tests, each written as a theorem about one input.
theorem euler_forty : euler 40 = 41 * 41 := by decide

theorem sumTo_four : sumTo 4 = triangle 4 := by decide

end FastLane
