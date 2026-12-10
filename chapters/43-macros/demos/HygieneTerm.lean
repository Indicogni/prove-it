-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HygieneTerm
Lesson 43-03: a term macro `plus_y` whose expansion binds a local `y := 1`, used on an argument
that is itself named `y` (a definition equal to `100`). What the result evaluates to, and what
Lean stored. Outputs pinned with `#guard_msgs`.
-/
namespace HygieneTerm

/-- `plus_y x` stands for `let y := 1; x + y`. -/
macro "plus_y " x:term:max : term => `(let y := 1; $x + y)

def y : Nat := 100

def r : Nat := plus_y y

#eval r -- @at e1

/-- info: 101 -/
#guard_msgs in
#eval r

/--
info: def HygieneTerm.r : Nat :=
have y := 1;
HygieneTerm.y + y
-/
#guard_msgs in
#print r

end HygieneTerm
