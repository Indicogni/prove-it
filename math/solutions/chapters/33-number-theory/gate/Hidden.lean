-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace PrimesAndResidues.Hidden
open PrimesAndResidues

/-- Witness: the hypothesis of part B can hold. 31 leaves remainder 3 after division by 4, and
`3 ^ 2 + 5 ^ 2` is not 31. -/
-- @lesson 33-04
theorem sum_two_sq_witness : 3 ^ 2 + 5 ^ 2 ≠ 31 :=
  sum_two_sq_ne 3 5 31 rfl

/-- Witness: your definition holds somewhere. 30030 is the product of the first six primes, and
30031 is the next number. -/
-- @lesson 33-02
theorem noCommonFactor_witness : NoCommonFactor 30030 30031 :=
  holds_family 30030 1

/-- Witness: the hypotheses of `necessary` can hold at once: 15 and 8 have no common factor, and 1
divides both. -/
-- @lesson 33-02
theorem necessary_witness : (1 : ℕ) = 1 :=
  necessary 15 8 1 holds_ref (Nat.one_dvd 15) (Nat.one_dvd 8)

/-- Part A at the chapter's number: there is a prime above 30031. -/
-- @lesson 33-03
theorem prime_above_30031 : ∃ p, 30031 < p ∧ Nat.Prime p :=
  exists_prime_gt 30031

/-- Part A says something: from it, no number is at least every prime. -/
-- @lesson 33-03
theorem no_largest_prime (m : ℕ) : ¬ ∀ p, Nat.Prime p → p ≤ m := by
  intro h
  obtain ⟨p, hlt, hp⟩ := exists_prime_gt m
  have hle := h p hp
  omega

/-- Part B at 7: it is not a sum of two squares, whatever the two squares are. -/
-- @lesson 33-04
theorem seven_not_two_sq (a b : ℕ) : a ^ 2 + b ^ 2 ≠ 7 :=
  sum_two_sq_ne a b 7 rfl

/-- Part B at a larger number: 1003 leaves remainder 3 after division by 4. -/
-- @lesson 33-04
theorem thousand_three_not_two_sq : 20 ^ 2 + 24 ^ 2 ≠ 1003 :=
  sum_two_sq_ne 20 24 1003 rfl

/-- Your definition at 508 and 509: 509 is the larger prime of the toy key, and 508 is one less. -/
-- @lesson 33-02
theorem toy_primes : NoCommonFactor 508 509 :=
  holds_family 508 1

/-- Your definition at 252 and 198: both are even. -/
-- @lesson 33-02
theorem not_252_198 : ¬ NoCommonFactor 252 198 := by
  intro h
  have h2 := necessary 252 198 2 h ⟨126, rfl⟩ ⟨99, rfl⟩
  omega

/-- Your definition at 77 and 91: they share 7 and no smaller prime. -/
-- @lesson 33-02
theorem not_77_91 : ¬ NoCommonFactor 77 91 := by
  intro h
  have h7 := necessary 77 91 7 h ⟨11, rfl⟩ ⟨13, rfl⟩
  omega

/-- Your definition at 10 and 12: the family with n = 4. -/
-- @lesson 33-02
theorem not_10_12 : ¬ NoCommonFactor 10 12 :=
  kills_family 4

end PrimesAndResidues.Hidden
