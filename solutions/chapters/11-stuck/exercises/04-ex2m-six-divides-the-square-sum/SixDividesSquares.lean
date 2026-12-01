-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SixDividesSquares
Core (math) for lesson 11-04. The sum `1 * 1 + 2 * 2 + … + n * n` is `n * (n + 1) * (2 * n + 1)`
divided by 6, and that division leaves no remainder. Here is the plan for "6 divides
`n * (n + 1) * (2 * n + 1)`": three lemmas and an assembly that checks. Prove the lemmas. The sum
formula itself is not part of this file.
-/
namespace SixDividesSquares

/-- Step 1: 2 divides `n * (n + 1) * (2 * n + 1)`. -/
theorem two_dvd_sq_sum (n : Nat) : 2 ∣ n * (n + 1) * (2 * n + 1) := by
  -- >>> GAP g1 (core): one of n and n + 1 is even; reach the whole product from that factor.
  have h : 2 ∣ n ∨ 2 ∣ n + 1 := by omega
  rcases h with h | h
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (2 * n + 1)
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (2 * n + 1)
  -- <<< GAP g1

/-- Step 2: 3 divides `n * (n + 1) * (2 * n + 1)`. -/
theorem three_dvd_sq_sum (n : Nat) : 3 ∣ n * (n + 1) * (2 * n + 1) := by
  -- >>> GAP g2 (core): split on the remainder of n; in one case the factor 3 is in 2 * n + 1.
  have h : 3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ n + 2 := by omega
  rcases h with h | h | h
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (2 * n + 1)
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (2 * n + 1)
  · have h' : 3 ∣ 2 * n + 1 := by omega
    exact Nat.dvd_mul_left_of_dvd h' (n * (n + 1))
  -- <<< GAP g2

/-- Step 3: a number divisible by 2 and by 3 is divisible by 6. -/
theorem six_dvd_of_two_three (m : Nat) (h2 : 2 ∣ m) (h3 : 3 ∣ m) : 6 ∣ m := by
  -- >>> GAP g3 (core): divisibility by fixed numbers is linear arithmetic.
  omega
  -- <<< GAP g3

/-- The goal, assembled from the three steps. -/
theorem six_dvd_sq_sum (n : Nat) : 6 ∣ n * (n + 1) * (2 * n + 1) :=
  six_dvd_of_two_three _ (two_dvd_sq_sum n) (three_dvd_sq_sum n)

/-- Witness: the hypotheses of step 3 hold together at 12. -/
theorem six_dvd_of_two_three_witness : 6 ∣ 12 :=
  six_dvd_of_two_three 12 (by decide) (by decide)

end SixDividesSquares
