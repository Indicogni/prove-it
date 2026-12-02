-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# DvdTerritory
Seven divisibility goals for lesson 33-01's Tactic Predictor. Three are about zero, two are about
the numbers 59 and 30031, and two have a variable in them. For each goal, which candidate closes
it, which fail, and why? Exactly one candidate closes each goal.
-/
namespace DvdTerritory

/-- Does zero divide zero? -/
theorem zero_dvd_zero : (0 : ℕ) ∣ 0 := by
  decide -- @at z1

/-- Does zero divide five? -/
theorem not_zero_dvd_five : ¬ (0 : ℕ) ∣ 5 := by
  decide -- @at z2

/-- Does five divide zero? -/
theorem five_dvd_zero : (5 : ℕ) ∣ 0 := by
  exact ⟨0, rfl⟩ -- @at z3

/-- Does 59 divide 30031? -/
theorem fifty_nine_dvd : 59 ∣ 30031 := by
  exact ⟨509, by norm_num⟩ -- @at t1

/-- Is 30031 prime? -/
theorem not_prime_30031 : ¬ Nat.Prime 30031 := by
  norm_num -- @at t2

/-- Six divides `n`. Does three? -/
theorem three_dvd_of_six_dvd (n : ℕ) (h : 6 ∣ n) : 3 ∣ n := by
  obtain ⟨c, hc⟩ := h -- @at t3
  exact ⟨2 * c, by rw [hc]; ring⟩

/-- `a` divides `n`. Does `a` divide twice `n`? -/
theorem dvd_two_mul (a n : ℕ) (h : a ∣ n) : a ∣ 2 * n := by
  obtain ⟨c, hc⟩ := h -- @at t4
  exact ⟨2 * c, by rw [hc]; ring⟩

end DvdTerritory
