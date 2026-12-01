-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VacuousLimiter
A rate limiter's configuration rules: at least 50 requests a second (`rate`), a burst of at least
twice the rate, and a burst of at most 80. Two theorems follow from the rules, with the same proof.
Do they both build? What do they tell you about the burst?
-/
namespace VacuousLimiter

theorem burst_is_huge (rate burst : Nat) (hMin : 50 ≤ rate) (hBurst : 2 * rate ≤ burst)
    (hCap : burst ≤ 80) : burst = 1000 := by
  omega

theorem burst_is_zero (rate burst : Nat) (hMin : 50 ≤ rate) (hBurst : 2 * rate ≤ burst)
    (hCap : burst ≤ 80) : burst = 0 := by
  omega

end VacuousLimiter
