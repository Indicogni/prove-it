-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EveryCommonDivisor
Every common divisor of 12 and 18 divides 30. The proof names an arbitrary number and its two
hypotheses, then uses one library fact about divisibility. Which number is arbitrary, and which
numbers are fixed?
-/
namespace EveryCommonDivisor

/-- If `d` divides 12 and 18, then `d` divides 30, for every natural number `d`. -/
theorem common_twelve_eighteen : ∀ d : Nat, d ∣ 12 → d ∣ 18 → d ∣ 30 := by
  intro d h12 h18 -- @at m1 -- @safe
  exact Nat.dvd_add h12 h18 -- @at m2 -- @safe

end EveryCommonDivisor
