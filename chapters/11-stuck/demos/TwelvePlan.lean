-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwelvePlan
Lesson 11-04's read-the-state item: a teammate's top-down plan for "12 divides the product of
four consecutive numbers". Every lemma is still `sorry`, and one of them was copied from an
earlier file. Does the plan check? If not, which lemma does not fit, and what should it say?
-/
namespace TwelvePlan

/-- Step 1: 3 divides the product of four consecutive numbers. -/
theorem three_dvd_prod4 (n : Nat) : 3 ∣ n * (n + 1) * (n + 2) * (n + 3) := by
  sorry

/-- Step 2: 4 divides the product of four consecutive numbers, copied from the warm-up. -/
theorem four_dvd_prod4 (n : Nat) : 4 ∣ n * (n + 1) * ((n + 2) * (n + 3)) := by
  sorry

/-- Step 3: a number divisible by 3 and by 4 is divisible by 12. -/
theorem twelve_dvd_of_three_four (m : Nat) (h3 : 3 ∣ m) (h4 : 4 ∣ m) : 12 ∣ m := by
  sorry

/-- The goal, assembled from the three steps. -/
theorem twelve_dvd_prod4 (n : Nat) : 12 ∣ n * (n + 1) * (n + 2) * (n + 3) :=
  twelve_dvd_of_three_four _ (three_dvd_prod4 n) (four_dvd_prod4 n)

end TwelvePlan
