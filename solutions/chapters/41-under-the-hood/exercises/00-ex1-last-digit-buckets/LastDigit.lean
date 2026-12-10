-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LastDigit
Warm-up 41-00-ex1. Group natural numbers by their last decimal digit: 13 and 23 share a bucket,
13 and 14 do not. You prove that "same last digit" is an equivalence relation, then that 13 and 23
have the same class. Nothing here is about how numbers are printed.
-/
namespace LastDigit

/-- Two natural numbers have the same last digit when they leave the same remainder on division
by 10. -/
def sameLast (a b : Nat) : Prop := a % 10 = b % 10

/-- "Same last digit" is reflexive, symmetric and transitive. -/
theorem sameLast_equiv : Equivalence sameLast := by
  -- >>> GAP g1 (warm-up): one goal per law; each is a fact about equations of remainders.
  constructor
  · intro a
    rfl
  · intro a b h
    exact h.symm
  · intro a b c h₁ h₂
    exact h₁.trans h₂
  -- <<< GAP g1

/-- The last-digit buckets: the relation together with its three laws. -/
def lastSetoid : Setoid Nat := ⟨sameLast, sameLast_equiv⟩

/-- 13 and 23 have the same class. -/
theorem class_13_23 : Quotient.mk lastSetoid 13 = Quotient.mk lastSetoid 23 := by
  -- >>> GAP g2 (warm-up): turn the equation of classes into a fact about the two numbers.
  apply Quotient.sound
  show 13 % 10 = 23 % 10
  rfl
  -- <<< GAP g2

end LastDigit
