-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdSubByEquation
Lesson 41-04: `gcdSub` from `GcdSubStuck.lean`, where `rfl` failed on a closed input. Lean
publishes an equation lemma for it, `gcdSub.eq_1`. Read its statement. Does one rewrite with it let
`rfl` finish a closed fact? The same holds for `euclid` from lesson 33-02, at the end.
-/
namespace GcdSubByEquation

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

/--
info: GcdSubByEquation.gcdSub.eq_1 (a b : Nat) :
  gcdSub a b = if a = 0 then b else if b = 0 then a else if a < b then gcdSub a (b - a) else gcdSub (a - b) b
-/
#guard_msgs in
#check gcdSub.eq_1

example : gcdSub 0 6 = 6 := by
  rw [gcdSub.eq_1] -- @at e1
  rfl -- @at e2

/-- Euclid's algorithm from lesson 33-02, the same shape: a measure, `b`, and a proof that it
shrinks at every call. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

/-- info: GcdSubByEquation.euclid.eq_1 (a b : Nat) : euclid a b = if b = 0 then a else euclid b (a % b) -/
#guard_msgs in
#check euclid.eq_1

example : euclid 6 0 = 6 := by
  rw [euclid.eq_1]
  rfl

end GcdSubByEquation
