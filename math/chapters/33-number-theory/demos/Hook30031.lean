-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# Hook30031
Chapter 33 hook. Multiply the first six primes and add one. The result has no prime factor among
the six. Is the result itself prime? Then two claims, written as Lean statements: one that a
careless reading of Euclid suggests, and the one Euclid made. Which one does the evidence refute?
-/
namespace Hook30031

/-- info: 30031 -/
#guard_msgs in
#eval 2 * 3 * 5 * 7 * 11 * 13 + 1

/-- info: 59 -/
#guard_msgs in
#eval Nat.minFac 30031

/-- info: 509 -/
#guard_msgs in
#eval 30031 / 59

/-- The product of the first six primes, plus one, written as a product. -/
theorem euclid_number_factors : 2 * 3 * 5 * 7 * 11 * 13 + 1 = 59 * 509 := by
  norm_num

/-- Is the product of the first six primes, plus one, a prime? -/
theorem euclid_number_not_prime : ¬ Nat.Prime (2 * 3 * 5 * 7 * 11 * 13 + 1) := by
  norm_num

/-- A careless reading: multiply any list of primes, add one, and the result is prime. -/
def ProductPlusOneIsPrime : Prop :=
  ∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → Nat.Prime (ps.prod + 1)

/-- The careless reading meets the first six primes. -/
theorem not_productPlusOneIsPrime : ¬ ProductPlusOneIsPrime := by
  intro h
  have hprime := h [2, 3, 5, 7, 11, 13] (by decide)
  simp only [List.prod_cons, List.prod_nil] at hprime
  norm_num at hprime

/-- Euclid's claim, in his own form: every list of primes leaves out some prime. Lesson 33-03
proves it. -/
def EuclidsClaim : Prop :=
  ∀ ps : List ℕ, (∀ p ∈ ps, Nat.Prime p) → ∃ q, Nat.Prime q ∧ q ∉ ps

end Hook30031
