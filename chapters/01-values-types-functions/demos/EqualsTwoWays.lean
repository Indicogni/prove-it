-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EqualsTwoWays
Lesson 01-05, a preview of chapter 03: `double 3 = 6` and `double 3 == 6` look alike. What type
does `#check` give each? And what do `#eval` and `#guard` do with the claim `double 3 = 7`?
-/
namespace EqualsTwoWays

/-- `double n` is `n + n`. -/
def double (n : Nat) : Nat := n + n

/-- info: double 3 = 6 : Prop -/
#guard_msgs in
#check double 3 = 6

/-- info: double 3 == 6 : Bool -/
#guard_msgs in
#check double 3 == 6

-- Given a claim, `#eval` and `#guard` decide it, as `decide` would, and build no proof.
/-- info: false -/
#guard_msgs in
#eval double 3 = 7

#guard double 3 = 6

end EqualsTwoWays
