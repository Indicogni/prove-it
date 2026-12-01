-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WfIrreducible
The greatest common divisor by repeated subtraction, the same definition as `gcdSub` in chapter
01's `DecideLimits.lean`. Lean accepts it with the measure `a + b`, and a `#guard` test runs it.
Does `decide` run it too (`WfRfl.lean` tries `rfl`)? If not, how does a proof get from
`gcdSub 12 18` to `6`? A second copy counts down a fuel argument instead: which of the two can
`decide` evaluate?
-/
namespace WfIrreducible

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

#guard gcdSub 12 18 == 6

/--
error: Tactic `decide` failed to reduce
  @decide (gcdSub 12 18 = 6) (instDecidableEqNat (gcdSub 12 18) 6)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (gcdSub 12 18).beq 6
-/
#guard_msgs in
example : gcdSub 12 18 = 6 := by decide

/-! Irreducible by default, not forever: `decide +kernel` asks the kernel to compute, and the
kernel unfolds `gcdSub`. -/
example : gcdSub 12 18 = 6 := by decide +kernel

/--
info: gcdSub.eq_1 : ∀ (a b : Nat),
  gcdSub a b = if a = 0 then b else if b = 0 then a else if a < b then gcdSub a (b - a) else gcdSub (a - b) b
-/
#guard_msgs in
#check @gcdSub.eq_1

/-- A proof that follows the computation one call at a time: `rw [gcdSub]` replaces the call by
the right-hand side of the equation, and `show` names the next call. -/
theorem gcdSub_12_18 : gcdSub 12 18 = 6 := by
  rw [gcdSub] -- @at w1
  show gcdSub 12 6 = 6 -- @at w2
  rw [gcdSub]
  show gcdSub 6 6 = 6
  rw [gcdSub]
  show gcdSub 0 6 = 6
  rw [gcdSub]
  rfl

/-- info: 'WfIrreducible.gcdSub' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms gcdSub

/-- The same steps, with a fuel argument that counts down: structural recursion. -/
def gcdFuel : Nat → Nat → Nat → Nat
  | 0, a, _ => a
  | fuel + 1, a, b =>
    if a = 0 then b
    else if b = 0 then a
    else if a < b then gcdFuel fuel a (b - a)
    else gcdFuel fuel (a - b) b

example : gcdFuel 30 12 18 = 6 := by decide
example : gcdFuel 30 12 18 = 6 := rfl

/-- info: 'WfIrreducible.gcdFuel' does not depend on any axioms -/
#guard_msgs in
#print axioms gcdFuel

end WfIrreducible
