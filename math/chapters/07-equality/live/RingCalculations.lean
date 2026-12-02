-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# RingCalculations
Three calculations of lesson 07-05, done by Mathlib's tactics. `square_of_sum` is the
real-number version of 07-05's worked `calc`, which multiplies out the square of a sum with one
library equation per link; `ring` does the whole calculation in one move. `next_square` is the same
kind of identity on natural numbers. `mean_between` is linear: `linarith` combines the hypothesis
with the goal, as `omega` does on `Nat`. Live link from 07-05's `:::from-math` fold; optional and
ungraded. It says nothing about fixed-width machine integers or floating-point numbers.
-/
namespace RingCalculations

/-- The square of a sum, for real numbers. -/
theorem square_of_sum (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by
  ring

/-- The next square, for natural numbers. -/
theorem next_square (n : ℕ) : (n + 1) ^ 2 = n ^ 2 + 2 * n + 1 := by
  ring

/-- The mean of two real numbers is at least the smaller one. -/
theorem mean_between (a b : ℝ) (h : a ≤ b) : a ≤ (a + b) / 2 := by
  linarith

end RingCalculations
