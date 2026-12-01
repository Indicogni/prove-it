-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NatTruncates
The chapter 01 hook and lesson 01-02: the same subtraction, 5 minus 7, asked once of the natural
numbers (`Nat`) and once of the integers (`Int`). What does each answer? And what does Lean
answer when the numbers carry no type at all?
-/
namespace NatTruncates

/-- info: 0 -/
#guard_msgs in
#eval (5 : Nat) - 7

/-- info: -2 -/
#guard_msgs in
#eval (5 : Int) - 7

/-- info: 0 -/
#guard_msgs in
#eval 5 - 7

#eval (5 : Nat) - 7 -- @at natSub
#eval (5 : Int) - 7 -- @at intSub
#eval 5 - 7 -- @at bareSub

end NatTruncates
