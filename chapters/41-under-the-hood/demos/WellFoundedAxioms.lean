-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WellFoundedAxioms
Lesson 41-03, a fact about this toolchain: a definition by well-founded recursion, `gcdSub` from
lesson 09-03 or `euclid` from lesson 33-02, has axioms of its own, before any theorem mentions it.
A structurally recursive definition of the same shape has none. Read the three lists.
-/
namespace WellFoundedAxioms

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

/-- info: 'WellFoundedAxioms.gcdSub' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms gcdSub

/-- Euclid's algorithm from lesson 33-02, the same shape: a measure, `b`, and a proof that it
shrinks at every call. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

/-- info: 'WellFoundedAxioms.euclid' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid

/-- The same steps with a fuel argument: structural recursion on `fuel`. -/
def gcdFuel : Nat → Nat → Nat → Nat
  | 0, a, _ => a
  | fuel + 1, a, b =>
    if a = 0 then b
    else if b = 0 then a
    else if a < b then gcdFuel fuel a (b - a)
    else gcdFuel fuel (a - b) b

/-- info: 'WellFoundedAxioms.gcdFuel' does not depend on any axioms -/
#guard_msgs in
#print axioms gcdFuel

end WellFoundedAxioms
