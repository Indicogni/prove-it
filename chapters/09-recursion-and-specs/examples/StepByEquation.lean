-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StepByEquation
A fact about one run of Euclid's algorithm, proved one call at a time through the equation
`euclid.eq_1`. What does `rw [euclid]` leave in the goal, and what does `show` turn it into?
The proof covers these two inputs only.
-/
namespace StepByEquation

/-- The remainder is smaller than the divisor, when the divisor is not 0. -/
theorem rem_lt (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (by omega)

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact rem_lt a b (by assumption)

#guard euclid 21 15 == 3

/-- Euclid's algorithm on 21 and 15, one call at a time. -/
theorem euclid_21_15 : euclid 21 15 = 3 := by
  rw [euclid] -- @at q1
  show euclid 15 6 = 3 -- @at q2
  rw [euclid] -- @at q3
  show euclid 6 3 = 3 -- @at q4
  rw [euclid] -- @at q5
  show euclid 3 0 = 3 -- @at q6
  rw [euclid] -- @at q7
  rfl -- @at q8

end StepByEquation
