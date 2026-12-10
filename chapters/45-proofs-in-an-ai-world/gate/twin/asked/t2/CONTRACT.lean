-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Gate 45 twin, package 2: the contract handed to the agent. A contract is a Lean file of
definitions and statements with `sorry` in place of every proof. This is course text: it is what
was agreed.

A calendar library decides leap years by the Gregorian rule: a year divisible by 4 is a leap year,
except a year divisible by 100, except again a year divisible by 400. The agent proves the three
theorems.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace LeapYearsContract

/-- The Gregorian rule. -/
def isLeap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- 2024 is a leap year. -/
theorem leap_2024 : isLeap 2024 = true := sorry

/-- 1900 is not a leap year. -/
theorem not_leap_1900 : isLeap 1900 = false := sorry

/-- The rule repeats every 400 years. -/
theorem leap_every_400 (y : Nat) : isLeap (y + 400) = isLeap y := sorry

end LeapYearsContract
