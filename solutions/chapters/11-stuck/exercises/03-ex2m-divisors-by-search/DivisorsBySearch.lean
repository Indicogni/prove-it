-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisorsBySearch
Core item for lesson 11-03, math lens. Three facts about divisibility on the natural numbers.
Two are one library lemma each; one needs two steps. Which one, and how do you find the
pieces?
-/
namespace DivisorsBySearch

/-- If `k` divides `m` and `m + n`, it divides `n`. -/
theorem dvd_right_of_dvd_add (k m n : Nat) (hm : k ∣ m) (hmn : k ∣ m + n) : k ∣ n := by
  -- >>> GAP g1 (core): a library fact about dividing a sum, used in one direction.
  exact (Nat.dvd_add_right hm).mp hmn
  -- <<< GAP g1

/-- A common divisor of `m` and `n` divides their difference (subtraction on `Nat` stops at 0). -/
theorem dvd_difference (k m n : Nat) (hm : k ∣ m) (hn : k ∣ n) : k ∣ m - n := by
  -- >>> GAP g2 (core): one library fact; read the goal, then the hypotheses.
  exact Nat.dvd_sub hm hn
  -- <<< GAP g2

/-- A divisor of a divisor of `c` divides every multiple `c * d`. -/
theorem dvd_mul_of_dvd_of_dvd (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c * d := by
  -- >>> GAP g3 (core): two steps; state the middle fact with have.
  have hac : a ∣ c := Nat.dvd_trans hab hbc
  exact Nat.dvd_mul_right_of_dvd hac d
  -- <<< GAP g3

/-- Witnesses: each theorem at small numbers; one `decide` per hypothesis, in order. -/
theorem dvd_right_of_dvd_add_witness : 3 ∣ 6 :=
  dvd_right_of_dvd_add 3 9 6 (by decide) (by decide)

theorem dvd_difference_witness : 3 ∣ 12 - 6 :=
  dvd_difference 3 12 6 (by decide) (by decide)

theorem dvd_mul_of_dvd_of_dvd_witness : 3 ∣ 12 * 5 :=
  dvd_mul_of_dvd_of_dvd 3 6 12 5 (by decide) (by decide)

end DivisorsBySearch
