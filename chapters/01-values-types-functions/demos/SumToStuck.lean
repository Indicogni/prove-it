-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumToStuck
Lessons 01-00 and 01-05: `sumTo 3` rewrites to a number, one line of the definition at a time.
What happens when the input is a variable `n`, a number no one has chosen? This file asks `rfl`
to compare `sumTo n` with the closed form, and keeps Lean's answer as its output.
-/
namespace SumToStuck

/-- `sumTo n` is 0 + 1 + … + n. One line for 0, and one line for each number after it, which
uses the line before; chapter 02 teaches this way of writing a definition. -/
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

example (n : Nat) : sumTo n = n * (n + 1) / 2 := by rfl

end SumToStuck
