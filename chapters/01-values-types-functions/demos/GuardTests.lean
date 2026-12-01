-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GuardTests
Lesson 01-05: two tests of `double`, written with `#guard`. A `#guard` line asks Lean to evaluate a
yes-or-no expression and to stop the build unless the answer is `true`. Which line stops it, and
what does Lean say?
-/
namespace GuardTests

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

#guard double 3 == 6

/--
error: Expression
  double 3 == 7
did not evaluate to `true`
-/
#guard_msgs in
#guard double 3 == 7

end GuardTests
