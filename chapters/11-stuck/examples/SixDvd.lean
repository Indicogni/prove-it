-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SixDvd
Lesson 11-04: the plan of `SixDvdPlan`, finished. 6 divides the product of any three consecutive
numbers. Each lemma closes one step of the plan; which step does each case split serve?
-/
namespace SixDvd

/-- Step 1: 2 divides the product of three consecutive numbers. -/
theorem two_dvd_prod (n : Nat) : 2 ∣ n * (n + 1) * (n + 2) := by
  have h : 2 ∣ n ∨ 2 ∣ n + 1 := by omega -- @at t1
  rcases h with h | h -- @at t2
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (n + 2) -- @at t3
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (n + 2) -- @at t4

/-- Step 2: 3 divides the product of three consecutive numbers. -/
theorem three_dvd_prod (n : Nat) : 3 ∣ n * (n + 1) * (n + 2) := by
  have h : 3 ∣ n ∨ 3 ∣ n + 1 ∨ 3 ∣ n + 2 := by omega -- @at u1
  rcases h with h | h | h -- @at u2
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (n + 2) -- @at u3
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (n + 2) -- @at u4
  · exact Nat.dvd_mul_left_of_dvd h (n * (n + 1)) -- @at u5

/-- Step 3: a number divisible by 2 and by 3 is divisible by 6. -/
theorem six_dvd_of_two_three (m : Nat) (h2 : 2 ∣ m) (h3 : 3 ∣ m) : 6 ∣ m := by
  omega -- @at v1

/-- The goal, assembled from the three steps. -/
theorem six_dvd_prod (n : Nat) : 6 ∣ n * (n + 1) * (n + 2) :=
  six_dvd_of_two_three _ (two_dvd_prod n) (three_dvd_prod n)

end SixDvd
