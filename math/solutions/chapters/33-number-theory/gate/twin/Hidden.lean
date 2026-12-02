-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PrimesAndResiduesTwin.Hidden
open PrimesAndResiduesTwin

/-- Witness: your definition holds somewhere. 1 is a greatest common divisor of 30030, the product
of the first six primes, and 30031. -/
-- @lesson 33-02
theorem isGcd_witness : IsGcd 1 30030 30031 :=
  holds_family 30030 1

/-- Witness: the hypotheses of `unique` can hold at once: 18 and 18 for 252 and 198. -/
-- @lesson 33-02
theorem unique_witness : (18 : ℕ) = 18 :=
  unique 18 18 252 198 holds_ref holds_ref

/-- Part A at 6: a prime above 6 and at most 721. -/
-- @lesson 33-03
theorem prime_between_six : ∃ p, Nat.Prime p ∧ 6 < p ∧ p ≤ Nat.factorial 6 + 1 :=
  exists_prime_between 6

/-- Part A says something: no number is at least every prime. -/
-- @lesson 33-03
theorem no_largest_prime (m : ℕ) : ¬ ∀ p, Nat.Prime p → p ≤ m := by
  intro h
  obtain ⟨p, hp, hlt, _⟩ := exists_prime_between m
  have hle := h p hp
  omega

/-- Part B at 7: no three squares add up to 7. -/
-- @lesson 33-04
theorem seven_not_three_sq (a b c : ℕ) : a ^ 2 + b ^ 2 + c ^ 2 ≠ 7 := by
  intro h
  have h7 := sum_three_sq_ne a b c
  rw [h] at h7
  exact h7 rfl

/-- Part B at 15: no three squares add up to 15. -/
-- @lesson 33-04
theorem fifteen_not_three_sq (a b c : ℕ) : a ^ 2 + b ^ 2 + c ^ 2 ≠ 15 := by
  intro h
  have h7 := sum_three_sq_ne a b c
  rw [h] at h7
  exact h7 rfl

/-- Your definition at 508 and 509: 1 is their greatest common divisor. -/
-- @lesson 33-02
theorem toy_primes : IsGcd 1 508 509 :=
  holds_family 508 1

/-- Your definition at 10 and 12: 1 is not their greatest common divisor. -/
-- @lesson 33-02
theorem not_one_10_12 : ¬ IsGcd 1 10 12 :=
  kills_family 4

/-- Your definition gives one answer: 6 is not a greatest common divisor of 252 and 198, since 18
is. -/
-- @lesson 33-02
theorem not_six_unique (h : IsGcd 6 252 198) : False := by
  have h6 := unique 6 18 252 198 h holds_ref
  omega

end PrimesAndResiduesTwin.Hidden
