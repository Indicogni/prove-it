-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# QuotientWitness
Lesson 33-01's witness function. A program asks "does `d` divide `n`?" by testing the remainder,
and when the answer is yes it hands back the quotient. What does it answer for 30031, and what may
you conclude about `n` when it answers `some q`?
-/
namespace QuotientWitness

/-- The quotient `n / d` when `d` leaves no remainder on `n`, and `none` otherwise. It tests with
`%` and computes with `/`; it says nothing about `∣` until a theorem connects them. -/
def quotientIfDivides (d n : ℕ) : Option ℕ :=
  if n % d = 0 then some (n / d) else none

#eval quotientIfDivides 59 30031 -- @at q59

#eval quotientIfDivides 60 30031 -- @at q60

#eval quotientIfDivides 0 0 -- @at q00

/-- When the function answers `some q`, the number `n` is `d` times `q`. Which branch of the `if`
produced the `some`, and what does that branch know? -/
theorem eq_mul_of_quotientIfDivides (d n q : ℕ) (h : quotientIfDivides d n = some q) :
    n = d * q := by
  unfold quotientIfDivides at h -- @at w1
  split at h -- @at w2
  case isFalse => contradiction -- @at w3
  case isTrue hmod =>
    cases h -- @at w4
    have hdvd : d ∣ n := Nat.dvd_of_mod_eq_zero hmod -- @at w5
    have heq : d * (n / d) = n := Nat.mul_div_cancel' hdvd -- @at w6
    exact heq.symm -- @at w7

/-- The function answers `some (n / d)` or `none`, whatever `d` and `n` are. Here the `if` is in
the goal. Split on its condition: in each case, which branch does the new hypothesis pick? -/
theorem quotientIfDivides_some_or_none (d n : ℕ) :
    quotientIfDivides d n = some (n / d) ∨ quotientIfDivides d n = none := by
  unfold quotientIfDivides -- @at b1
  by_cases hmod : n % d = 0 -- @at b2
  · simp [hmod] -- @at b3
  · simp [hmod] -- @at b4

end QuotientWitness
