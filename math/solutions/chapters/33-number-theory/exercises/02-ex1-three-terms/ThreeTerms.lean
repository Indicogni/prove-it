-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ThreeTerms
Warm-up for lesson 33-02. The worked proof shows that the gcd of `a` and `b` divides
`a * x + b * y`. Adapt it to a sum with a third term, `a * b * z`. Natural numbers only; nothing
here says which combinations reach the gcd itself.
-/
namespace ThreeTerms

/-- Worked: the gcd of `a` and `b` divides every combination `a * x + b * y`. -/
theorem gcd_dvd_combination (a b x y : ℕ) : Nat.gcd a b ∣ a * x + b * y := by
  set d := Nat.gcd a b with hd
  have h1 : d ∣ a := Nat.gcd_dvd_left a b
  have h2 : d ∣ b := Nat.gcd_dvd_right a b
  exact Nat.dvd_add (Nat.dvd_mul_right_of_dvd h1 x) (Nat.dvd_mul_right_of_dvd h2 y)

/-- The gcd of `a` and `b` also divides `a * x + b * y + a * b * z`. -/
theorem gcd_dvd_three_terms (a b x y z : ℕ) : Nat.gcd a b ∣ a * x + b * y + a * b * z := by
  -- >>> GAP g1 (warm-up): name the gcd with `set`, as the worked proof does, then add a third term.
  set d := Nat.gcd a b with hd
  have h1 : d ∣ a := Nat.gcd_dvd_left a b
  have h2 : d ∣ b := Nat.gcd_dvd_right a b
  have h3 : d ∣ a * b * z := Nat.dvd_mul_right_of_dvd (Nat.dvd_mul_right_of_dvd h1 b) z
  exact Nat.dvd_add
    (Nat.dvd_add (Nat.dvd_mul_right_of_dvd h1 x) (Nat.dvd_mul_right_of_dvd h2 y)) h3
  -- <<< GAP g1

end ThreeTerms
