-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NoDecisionForIsEven
Lesson 03-01. Three ways to ask Lean whether 4 is even, using the statement `IsEven 4` where a
`Bool` would be needed: the tactic `decide`, the command `#eval`, and an `if` in a program.
Check the file and read each message.
-/
namespace NoDecisionForIsEven

/-- `IsEven n` states that `n` is even. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

example : IsEven 4 := by
  decide

#eval IsEven 4

def fourWord : String := if IsEven 4 then "even" else "odd"

end NoDecisionForIsEven
