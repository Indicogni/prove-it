-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GroupingStates
Lesson 43-02 (read-the-proof-state item `43-02-st`): the operator `==>` for Boolean implication,
declared right-associative in one section and left-associative in another. In each section the
same chain is evaluated, printed with `pp.notation` (and `pp.fieldNotation`) off, and stated in a theorem whose first step
unfolds `implies`, so that the goal shows which grouping Lean built. Outputs pinned with
`#guard_msgs`; read the goals at anchors `r1` and `l1`.
-/
namespace GroupingStates

/-- Boolean implication: `false` only when `a` is `true` and `b` is `false`. -/
def implies (a b : Bool) : Bool := !a || b

section RightAssoc

local infixr:25 " ==> " => implies

/-- info: true -/
#guard_msgs in
#eval false ==> false ==> false

/-- info: implies a (implies (and b c) d) : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
variable (a b c d : Bool) in
#check a ==> b && c ==> d

/-- What does a chain of two implications say, under this declaration? -/
theorem chain_right (a b c : Bool) : (a ==> b ==> c) = (a && b ==> c) := by
  unfold implies -- @at r1
  revert a b c
  decide

end RightAssoc

section LeftAssoc

local infixl:25 " ==> " => implies

/-- info: false -/
#guard_msgs in
#eval false ==> false ==> false

/-- info: implies (implies a (and b c)) d : Bool -/
#guard_msgs in
set_option pp.notation false in
set_option pp.fieldNotation false in
variable (a b c d : Bool) in
#check a ==> b && c ==> d

/-- What does a chain of two implications say, under this declaration? -/
theorem chain_left (a b c : Bool) : (a ==> b ==> c) = (a && !b || c) := by
  unfold implies -- @at l1
  revert a b c
  decide

end LeftAssoc

end GroupingStates
