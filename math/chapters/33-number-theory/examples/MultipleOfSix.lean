-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# MultipleOfSix
Lesson 33-01's math example. Six divides `n`; does three? On paper you write `n = 6c` and regroup.
In Lean the hypothesis is a pair, a witness and an equation: how do you take it apart, and which
witness do you hand back? Natural numbers only.
-/
namespace MultipleOfSix

/-- Every multiple of six is a multiple of three. -/
theorem three_dvd_of_six_dvd (n : ℕ) (h : 6 ∣ n) : 3 ∣ n := by
  obtain ⟨c, hc⟩ := h -- @at m1
  exact ⟨2 * c, by rw [hc]; ring⟩ -- @at m2

/-- The same statement again. The divisors are numerals: which tactic from chapter 07 reads that? -/
theorem three_dvd_of_six_dvd_by_omega (n : ℕ) (h : 6 ∣ n) : 3 ∣ n := by
  omega -- @at m3

end MultipleOfSix
