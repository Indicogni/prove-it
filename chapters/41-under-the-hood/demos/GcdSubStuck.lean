-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdSubStuck
Lesson 41-04 (misconception M93, final placement): `gcdSub` from lesson 09-03, defined by
well-founded recursion. A `#guard` test runs it. Does `rfl` prove the same fact?
-/
namespace GcdSubStuck

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

#guard gcdSub 12 18 == 6

example : gcdSub 12 18 = 6 := rfl

end GcdSubStuck
