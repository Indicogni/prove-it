-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MacroGoneAfter
Lesson 43-01: a definition written with the macro `twice!`, then what Lean stored for it
(`#print`) and what running it gives (`#eval`). Look for the macro's name in each output.
Outputs pinned with `#guard_msgs`.
-/
namespace MacroGoneAfter

/-- `twice! x` stands for `x + x`. -/
macro "twice! " x:term:max : term => `($x + $x)

def six : Nat := twice! 3

/--
info: def MacroGoneAfter.six : Nat :=
3 + 3
-/
#guard_msgs in
#print six

/-- info: 6 -/
#guard_msgs in
#eval six

end MacroGoneAfter
