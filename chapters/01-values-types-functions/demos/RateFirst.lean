-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RateFirst
Lesson 01-06: `applyRate` takes the section variable `rate` as an argument. Which number is the
rate in `applyRate 20 50`, and what is `applyRate 80` without a second number?
-/
namespace RateFirst

section Pricing

variable (rate : Nat)

/-- `price` with `rate` percent added, rounded down. -/
def applyRate (price : Nat) : Nat := price + price * rate / 100

end Pricing

/-- info: 60 -/
#guard_msgs in
#eval applyRate 20 50

/-- info: 30 -/
#guard_msgs in
#eval applyRate 50 20

/--
error: Type mismatch
  applyRate 80
has type
  Nat → Nat
but is expected to have type
  Nat
-/
#guard_msgs in
example : Nat := applyRate 80

end RateFirst
