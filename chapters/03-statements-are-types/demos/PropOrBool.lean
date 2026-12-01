-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PropOrBool
Lesson 03-01. Two definitions of "even": `isEven` returns a `Bool`, and `IsEven` returns a
`Prop`. The `#check` and `#eval` lines ask Lean what kind of thing each expression is, and what
it evaluates to. Each comment above a command is what Lean printed, locked in by `#guard_msgs`.
-/
namespace PropOrBool

/-- `isEven n` computes whether `n` is even: the answer is `true` or `false`. -/
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

/-- `IsEven n` states that `n` is even: a statement, which may or may not have a proof. -/
def IsEven : Nat → Prop
  | 0 => True
  | 1 => False
  | n + 2 => IsEven n

/-- info: 2 + 2 = 5 : Prop -/
#guard_msgs in
#check 2 + 2 = 5

/-- info: 2 + 2 == 5 : Bool -/
#guard_msgs in
#check 2 + 2 == 5

/-- info: false -/
#guard_msgs in
#eval 2 + 2 == 5

/-- info: isEven 4 : Bool -/
#guard_msgs in
#check isEven 4

/-- info: true -/
#guard_msgs in
#eval isEven 4

/-- info: IsEven 4 : Prop -/
#guard_msgs in
#check IsEven 4

/-- info: IsEven 3 : Prop -/
#guard_msgs in
#check IsEven 3

/-- info: isEven 4 = true : Prop -/
#guard_msgs in
#check isEven 4 = true

end PropOrBool
