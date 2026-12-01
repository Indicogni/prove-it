-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LimiterClash
The limiter's rules from `demos/VacuousLimiter.lean`. Can any rate and burst meet them with the
cap at 80? With the cap at 500, which rate and burst do?
-/
namespace LimiterClash

/-- The original rules, with the cap at 80, lead to `False` for every rate and burst. -/
theorem limiter_clash :
    ∀ rate burst : Nat, 50 ≤ rate → 2 * rate ≤ burst → burst ≤ 80 → False := by
  intro rate burst hMin hBurst hCap -- @at s1
  omega -- @at s2

/-- The fixed rules, with the cap at 500: one rate and one burst that meet all three. -/
theorem limiter_witness :
    ∃ rate burst : Nat, 50 ≤ rate ∧ 2 * rate ≤ burst ∧ burst ≤ 500 :=
  ⟨50, 100, by decide⟩

/-- Under the fixed rules: the rate is at most 250, and the burst is at least 100. -/
theorem rate_in_range (rate burst : Nat) (hMin : 50 ≤ rate) (hBurst : 2 * rate ≤ burst)
    (hCap : burst ≤ 500) : rate ≤ 250 ∧ 100 ≤ burst := by
  omega -- @at s3

end LimiterClash
