-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SixDvdHalf
Lesson 11-04: the plan of `SixDvdPlan` with two of its three lemmas proved. Which `sorry`
warnings are left, and does the main theorem still depend on `sorryAx`?
-/
namespace SixDvdHalf

/-- Step 1: 2 divides the product of three consecutive numbers. -/
theorem two_dvd_prod (n : Nat) : 2 ∣ n * (n + 1) * (n + 2) := by
  have h : 2 ∣ n ∨ 2 ∣ n + 1 := by omega
  rcases h with h | h
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h (n + 1)) (n + 2)
  · exact Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_left_of_dvd h n) (n + 2)

/-- Step 2: 3 divides the product of three consecutive numbers. -/
theorem three_dvd_prod (n : Nat) : 3 ∣ n * (n + 1) * (n + 2) := by
  sorry

/-- Step 3: a number divisible by 2 and by 3 is divisible by 6. -/
theorem six_dvd_of_two_three (m : Nat) (h2 : 2 ∣ m) (h3 : 3 ∣ m) : 6 ∣ m := by
  omega

/-- The goal, assembled from the three steps. -/
theorem six_dvd_prod (n : Nat) : 6 ∣ n * (n + 1) * (n + 2) :=
  six_dvd_of_two_three _ (two_dvd_prod n) (three_dvd_prod n)

/-- info: 'SixDvdHalf.six_dvd_prod' depends on axioms: [propext, sorryAx, Quot.sound] -/
#guard_msgs in
#print axioms six_dvd_prod

end SixDvdHalf
