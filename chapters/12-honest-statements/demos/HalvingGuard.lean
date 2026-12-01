-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HalvingGuard
The `average` of two numbers from 01-03, which rounds down. On paper, twice the average of `a`
and `b` is `a + b`. In `Nat`, is it true for every `a` and `b`? Which hypothesis makes it true?
Last, a statement about dividing by `b` that holds even when `b` is 0. What does `0 ∣ a` say about
`a`, and does the statement claim anything false at `b = 0`?
-/
namespace HalvingGuard

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

theorem double_average_fails : ¬ ∀ a b : Nat, 2 * average a b = a + b := by
  intro h
  have h01 := h 0 1
  contradiction

theorem double_average (a b : Nat) (h : 2 ∣ a + b) : 2 * average a b = a + b := by
  unfold average
  omega

#eval 2 * average 0 1 -- @at twiceHalf

#eval (0 : Nat) / 0 * 0 -- @at zeroQuotient

theorem zero_dvd_forces_zero (a : Nat) (h : 0 ∣ a) : a = 0 := by
  omega

theorem quotient_at_zero (a : Nat) (h : 0 ∣ a) : a / 0 * 0 = a := by
  omega

end HalvingGuard
