-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# OmegaVariableDivisor
Two divisibility facts. In the first the divisors are numerals; in the second the divisor is a
variable `a`. `omega` tries both. Which one does it close, and what does its message say about
the other?
-/
namespace OmegaVariableDivisor

theorem three_dvd_of_six_dvd (n : ℕ) (h : 6 ∣ n) : 3 ∣ n := by
  omega

theorem dvd_two_mul_of_dvd (a n : ℕ) (h : a ∣ n) : a ∣ 2 * n := by
  omega

end OmegaVariableDivisor
