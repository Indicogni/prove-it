-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdSubStuck
Lesson 41-04 (misconception M93, final placement): `gcdSub` from lesson 09-03, defined by
well-founded recursion. A `#guard` test runs it. Does `rfl` prove the same fact? Below it,
`euclid` from lesson 33-02, defined the same way, meets the same `rfl`.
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

/-- Euclid's algorithm from lesson 33-02, the same shape: a measure, `b`, and a proof that it
shrinks at every call. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

#guard euclid 12 18 == 6

/--
error: Type mismatch
  rfl
has type
  ?m.9 = ?m.9
but is expected to have type
  euclid 12 18 = 6
-/
#guard_msgs in
example : euclid 12 18 = 6 := rfl

end GcdSubStuck
