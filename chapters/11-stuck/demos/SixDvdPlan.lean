-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SixDvdPlan
Lesson 11-04: a top-down plan for "6 divides the product of three consecutive numbers". The
main theorem is assembled from three lemmas, and each lemma is still `sorry`. Does the plan check?
How many warnings does Lean print, and what does `#print axioms` say about the main theorem?
-/
namespace SixDvdPlan

/-- Step 1: 2 divides the product of three consecutive numbers. -/
theorem two_dvd_prod (n : Nat) : 2 ∣ n * (n + 1) * (n + 2) := by
  sorry -- @at p1

/-- Step 2: 3 divides the product of three consecutive numbers. -/
theorem three_dvd_prod (n : Nat) : 3 ∣ n * (n + 1) * (n + 2) := by
  sorry -- @at p2

/-- Step 3: a number divisible by 2 and by 3 is divisible by 6. -/
theorem six_dvd_of_two_three (m : Nat) (h2 : 2 ∣ m) (h3 : 3 ∣ m) : 6 ∣ m := by
  sorry -- @at p3

/-- The goal, assembled from the three steps. -/
theorem six_dvd_prod (n : Nat) : 6 ∣ n * (n + 1) * (n + 2) :=
  six_dvd_of_two_three _ (two_dvd_prod n) (three_dvd_prod n)

/-- info: 'SixDvdPlan.six_dvd_prod' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms six_dvd_prod

end SixDvdPlan
