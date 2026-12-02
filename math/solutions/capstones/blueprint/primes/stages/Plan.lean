-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.IntervalCases
import Mathlib.Order.Preorder.Finite
/-!
# PrimesThreeModFour, blueprint stage 1
Statements first: the five nodes with `sorry` as every proof, and the main theorem and the
bridge written already, citing the nodes, so `./prove deps` shows them blocked. The course's own
blueprint of option (a); compare it with yours after you have drawn your own.
-/
namespace PrimesThreeModFour

/-- Node 1: every divisor of a number that leaves remainder 3 after division by 4 is odd. -/
theorem mod_two_eq_one_of_dvd (d m : ℕ) (hd : d ∣ m) (hm : m % 4 = 3) : d % 2 = 1 := by
  sorry

/-- Node 2: if `a` leaves remainder 1 and `a * b` leaves remainder 3, then `b` leaves
remainder 3. -/
theorem mod_four_eq_three_of_mul (a b : ℕ) (ha : a % 4 = 1) (h : a * b % 4 = 3) : b % 4 = 3 := by
  sorry

/-- Node 3, the heart: a number that leaves remainder 3 has a prime factor that leaves
remainder 3. -/
theorem exists_prime_dvd_mod_four_eq_three (m : ℕ) (hm : m % 4 = 3) :
    ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3 := by
  sorry

/-- Node 4: `4 * n! - 1` leaves remainder 3. -/
theorem four_mul_factorial_sub_one_mod_four (n : ℕ) : (4 * n.factorial - 1) % 4 = 3 := by
  sorry

/-- Node 5: a prime that divides `4 * n! - 1` is larger than `n`. -/
theorem lt_of_prime_dvd_four_mul_factorial_sub_one (n p : ℕ) (hp : p.Prime)
    (hd : p ∣ 4 * n.factorial - 1) : n < p := by
  sorry

/-- The main theorem. -/
theorem exists_prime_mod_four_eq_three_gt (n : ℕ) : ∃ p, n < p ∧ p.Prime ∧ p % 4 = 3 := by
  obtain ⟨p, hp, hd, h3⟩ :=
    exists_prime_dvd_mod_four_eq_three _ (four_mul_factorial_sub_one_mod_four n)
  exact ⟨p, lt_of_prime_dvd_four_mul_factorial_sub_one n p hp hd, hp, h3⟩

/-- The bridge to Mathlib's `Set.Infinite`. -/
theorem infinite_setOfPred_prime_mod_four_eq_three : {p : ℕ | p.Prime ∧ p % 4 = 3}.Infinite := by
  apply Set.infinite_of_forall_exists_gt
  intro n
  obtain ⟨p, hlt, hp, h3⟩ := exists_prime_mod_four_eq_three_gt n
  exact ⟨p, ⟨hp, h3⟩, hlt⟩

end PrimesThreeModFour
