-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SectionVariable
Lesson 01-06: `variable` declares an argument once for a whole `section`. `applyRate` uses the
variable `rate` but does not list it. How many arguments does `applyRate` take, inside the section
and after it ends?
-/
namespace SectionVariable

section Pricing

variable (rate : Nat)

/-- `price` with `rate` percent added, rounded down. -/
def applyRate (price : Nat) : Nat := price + price * rate / 100

/-- info: SectionVariable.applyRate (rate price : Nat) : Nat -/
#guard_msgs in
#check applyRate

end Pricing

/-- info: SectionVariable.applyRate (rate price : Nat) : Nat -/
#guard_msgs in
#check applyRate

/-- info: 60 -/
#guard_msgs in
#eval applyRate 20 50

end SectionVariable
