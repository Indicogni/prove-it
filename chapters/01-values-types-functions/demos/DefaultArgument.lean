-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DefaultArgument
Lesson 01-04: an explicit argument, in round brackets, can carry a default value, written
`(x : T := v)`. What does `withTip 50` give when the call leaves the tip out?
-/
namespace DefaultArgument

/-- A bill with a tip added; the tip is 10 unless the call gives another. -/
def withTip (bill : Nat) (tip : Nat := 10) : Nat := bill + tip

/-- info: 60 -/
#guard_msgs in
#eval withTip 50

/-- info: 55 -/
#guard_msgs in
#eval withTip 50 5

#eval withTip 50 -- @at tipDefault
#eval withTip 50 5 -- @at tipGiven

end DefaultArgument
