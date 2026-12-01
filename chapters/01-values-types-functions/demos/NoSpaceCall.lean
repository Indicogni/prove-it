-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoSpaceCall
Lesson 01-03: the same call with no space between the function and the parenthesis, as most
programming languages write it. Where does Lean think the expression ends?
-/
namespace NoSpaceCall

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

def middle : Nat := average(4, 7)

end NoSpaceCall
