-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# GcdCombination
Lesson 33-02's math example. The gcd of `a` and `b` divides `a` and divides `b`. Does it divide
every sum of multiples `a * x + b * y`? The expression `Nat.gcd a b` would sit in every line of
the proof: watch what `set` does to the context and to the goal. Natural numbers and natural
coefficients only.
-/
namespace GcdCombination

/-- The gcd of `a` and `b` divides every combination `a * x + b * y`. -/
theorem gcd_dvd_combination (a b x y : ℕ) : Nat.gcd a b ∣ a * x + b * y := by
  set d := Nat.gcd a b with hd -- @at c1
  have h1 : d ∣ a := Nat.gcd_dvd_left a b -- @at c2
  have h2 : d ∣ b := Nat.gcd_dvd_right a b -- @at c3
  exact Nat.dvd_add (Nat.dvd_mul_right_of_dvd h1 x) (Nat.dvd_mul_right_of_dvd h2 y) -- @at c4

end GcdCombination
