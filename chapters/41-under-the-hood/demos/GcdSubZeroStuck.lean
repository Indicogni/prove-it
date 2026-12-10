-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdSubZeroStuck
Lesson 41-04: `gcdSub` from `GcdSubStuck.lean`, on the smallest input there is. With `a = 0` the
first `if` already gives the answer, `6`, and no subtraction is left to do. Does `rfl` prove it?
-/
namespace GcdSubZeroStuck

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

example : gcdSub 0 6 = 6 := rfl

end GcdSubZeroStuck
