-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NatDivision
Lesson 03-01. The status check `isSuccess` divides the code by 100 and compares the result with 2.
What does `/` do on natural numbers when the division does not come out even? Each comment above
a command is what Lean printed, locked in by `#guard_msgs`.
-/
namespace NatDivision

/-- `isSuccess code` is `true` for the HTTP success codes, 200 to 299. -/
def isSuccess (code : Nat) : Bool := code / 100 == 2

/-- info: 2 -/
#guard_msgs in
#eval 250 / 100

/-- info: 4 -/
#guard_msgs in
#eval 404 / 100

/-- info: true -/
#guard_msgs in
#eval isSuccess 250

end NatDivision
