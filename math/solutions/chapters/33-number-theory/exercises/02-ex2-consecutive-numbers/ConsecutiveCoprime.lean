-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ConsecutiveCoprime
Core item for lesson 33-02. Two numbers next to each other, `n` and `n + 1`: which numbers divide
both of them? Prove that their gcd is `1`, for every `n`. Natural numbers only.
-/
namespace ConsecutiveCoprime

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Consecutive natural numbers have no common factor above `1`: their gcd is `1`. -/
theorem gcd_succ_eq_one (n : ℕ) : Nat.gcd n (n + 1) = 1 := by
  -- >>> GAP g1 (core): a common divisor of n and n + 1 divides their difference.
  set d := Nat.gcd n (n + 1) with hd
  have h1 : d ∣ n := Nat.gcd_dvd_left n (n + 1)
  have h2 : d ∣ n + 1 := Nat.gcd_dvd_right n (n + 1)
  have h3 : d ∣ 1 := (Nat.dvd_add_right h1).mp h2
  exact Nat.dvd_one.mp h3
  -- <<< GAP g1

end ConsecutiveCoprime
