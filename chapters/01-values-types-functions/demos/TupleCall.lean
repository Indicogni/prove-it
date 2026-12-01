-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TupleCall
Lesson 01-03: a call written the way most programming languages write it, with the two arguments
in parentheses and a comma between them, and a space before the parenthesis. How many arguments
does Lean see?
-/
namespace TupleCall

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/--
error: Application type mismatch: The argument
  (4, 7)
has type
  ?m.4 × ?m.6
but is expected to have type
  Nat
in the application
  average (4, 7)
-/
#guard_msgs in
#eval average (4, 7)

/-- info: (4, 7) : Nat × Nat -/
#guard_msgs in
#check (4, 7)

end TupleCall
