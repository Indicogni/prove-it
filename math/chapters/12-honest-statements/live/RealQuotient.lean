-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# RealQuotient
The junk value of lesson 12-03 over the real numbers. Mathlib defines `x / 0` as `0` for every
real `x`, so `1 / 0 = 0` is a theorem. The law `x / x = 1` therefore carries the hypothesis
`x ≠ 0`, and the unguarded law is false at `x = 0`. Live link from 12-03's `:::from-math` fold;
optional and ungraded. It says nothing about floating-point division.
-/
namespace RealQuotient

/-- Dividing by zero gives the junk value `0`. -/
theorem one_div_zero : (1 : ℝ) / 0 = 0 := div_zero 1

/-- The guarded law: a nonzero real divided by itself is `1`. -/
theorem div_self_of_ne (x : ℝ) (h : x ≠ 0) : x / x = 1 := div_self h

/-- The unguarded law is false: at `x = 0` its left side is `0`. -/
theorem not_forall_div_self : ¬ ∀ x : ℝ, x / x = 1 := by
  intro h
  have h0 := h 0
  rw [div_zero] at h0
  exact zero_ne_one h0

end RealQuotient
