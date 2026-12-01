-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IfChooses
Lesson 01-03: `absDiff a b` is the distance between two natural numbers. It uses `if` to subtract
the smaller from the larger. Compare it with plain subtraction on the same two numbers.
-/
namespace IfChooses

/-- The distance between `a` and `b`: the larger minus the smaller. -/
def absDiff (a b : Nat) : Nat := if a < b then b - a else a - b

/-- info: 4 -/
#guard_msgs in
#eval absDiff 3 7

/-- info: 0 -/
#guard_msgs in
#eval 3 - 7

/-- info: 4 -/
#guard_msgs in
#eval absDiff 7 3

end IfChooses
