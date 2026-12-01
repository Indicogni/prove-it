-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EuclidSteps
Euclid's algorithm: replace `(a, b)` by `(b, a % b)` until `b` is 0. The measure is the second
argument, `b`, and the lemma `rem_lt` says it shrinks. Which fact about remainders does `rem_lt`
rest on, and how does a proof about `euclid` get past its `if`? Nothing here proves that `euclid`
returns a greatest common divisor.
-/
namespace EuclidSteps

/-- The remainder is smaller than the divisor, when the divisor is not 0. -/
theorem rem_lt (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (by omega)

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact rem_lt a b (by assumption) -- @at dec

#guard euclid 1071 462 == 21
#guard euclid 462 1071 == 21
#guard euclid 7 0 == 7

/-- With the divisor 0, Euclid's algorithm returns its first argument. Which case of the proof is
the one that cannot happen? -/
theorem euclid_zero (a : Nat) : euclid a 0 = a := by
  rw [euclid] -- @at z1
  split -- @at z2
  · rfl -- @at z3
  · contradiction -- @at z4

/-- One step of Euclid's algorithm, when the divisor is not 0. -/
theorem euclid_step (a b : Nat) (h : ¬b = 0) : euclid a b = euclid b (a % b) := by
  rw [euclid] -- @at t1
  split -- @at t2
  · contradiction -- @at t3
  · rfl -- @at t4

/-- info: 'EuclidSteps.euclid' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms euclid

end EuclidSteps
