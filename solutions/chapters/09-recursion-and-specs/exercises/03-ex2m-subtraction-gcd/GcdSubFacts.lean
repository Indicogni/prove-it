-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GcdSubFacts
Core exercise (math lens) for lesson 09-03. Euclid's algorithm, with its decrease lemma and one
fact proved through its equation, is the model, complete. `gcdSub` computes the greatest common
divisor by repeated subtraction, with the measure `a + b`. Prove two facts about it through its
equation, one call at a time. Nothing here proves that `gcdSub` returns a greatest common divisor.
-/
namespace GcdSubFacts

/-- The model's decrease lemma: the remainder is smaller than the divisor, when the divisor is
not 0. -/
theorem rem_lt (a b : Nat) (h : ¬b = 0) : a % b < b :=
  Nat.mod_lt a (by omega)

/-- The model: Euclid's algorithm, with the measure `b` and the proof that it shrinks. -/
def euclid (a b : Nat) : Nat :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact rem_lt a b (by assumption)

/-- The model's fact: with the divisor 0, Euclid's algorithm returns its first argument. -/
theorem euclid_zero (a : Nat) : euclid a 0 = a := by
  rw [euclid]
  split
  · rfl
  · contradiction

/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega

#guard gcdSub 12 18 == 6
#guard gcdSub 7 0 == 7
#guard gcdSub 9 9 == 9

/-- With 0 on the right, `gcdSub` returns the number on the left. -/
theorem gcdSub_zero_right (a : Nat) : gcdSub a 0 = a := by
  -- >>> GAP g1 (core): open the equation once and take the `if`s apart, as in euclid_zero.
  rw [gcdSub]
  split
  · omega
  · split
    · rfl
    · contradiction
  -- <<< GAP g1

/-- The greatest common divisor of a number with itself, by subtraction, is that number. -/
theorem gcdSub_self (a : Nat) : gcdSub a a = a := by
  -- >>> GAP g2 (core): this run makes one recursive call, so you open the equation twice.
  rw [gcdSub]
  split
  · rfl
  · split
    · omega
    · have h0 : a - a = 0 := by omega
      rw [h0, gcdSub]
      split
      · rfl
      · contradiction
  -- <<< GAP g2

end GcdSubFacts
