-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FunctionsHaveNoPrinter
Lesson 01-03: a function is a value, so can `#eval` show one? Here are `double` with no argument,
and `average` with one of its two.
-/
namespace FunctionsHaveNoPrinter

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/--
error: could not synthesize a `Repr` or `ToString` instance for type
  Nat → Nat
-/
#guard_msgs in
#eval double

/--
error: could not synthesize a `Repr` or `ToString` instance for type
  Nat → Nat
-/
#guard_msgs in
#eval average 4

end FunctionsHaveNoPrinter
