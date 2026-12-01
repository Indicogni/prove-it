-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PlanMismatch
Lesson 11-04's error: the top-down plan of `SixDvdPlan`, with one lemma stated a little
differently. Every lemma is still `sorry`. Does the plan still check?
-/
namespace PlanMismatch

/-- Step 1: 2 divides the product of three consecutive numbers. -/
theorem two_dvd_prod (n : Nat) : 2 ∣ n * (n + 1) * (n + 2) := by
  sorry

/-- Step 2, as first written down. -/
theorem three_dvd_prod (n : Nat) : 3 ∣ n * (n + 1) := by
  sorry

/-- Step 3: a number divisible by 2 and by 3 is divisible by 6. -/
theorem six_dvd_of_two_three (m : Nat) (h2 : 2 ∣ m) (h3 : 3 ∣ m) : 6 ∣ m := by
  sorry

/-- The goal, assembled from the three steps. -/
theorem six_dvd_prod (n : Nat) : 6 ∣ n * (n + 1) * (n + 2) :=
  six_dvd_of_two_three _ (two_dvd_prod n) (three_dvd_prod n)

end PlanMismatch
