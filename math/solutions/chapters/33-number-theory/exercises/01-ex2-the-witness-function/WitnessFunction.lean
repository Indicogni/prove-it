-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.NormNum
/-!
# WitnessFunction
Core item for lesson 33-01. `quotientIfDivides` is the witness function: it tests the remainder
and, when it is 0, returns the quotient. Lesson 33-01 proved that an answer `some q` gives
`n = d * q`. Here you prove the other direction: when `d` divides `n`, the function answers
`some (n / d)`. Natural numbers only; nothing here is about the function's speed.
-/
namespace WitnessFunction

/-- The quotient `n / d` when `d` leaves no remainder on `n`, and `none` otherwise. -/
def quotientIfDivides (d n : ℕ) : Option ℕ :=
  if n % d = 0 then some (n / d) else none

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- When `d` divides `n`, the witness function finds the quotient. -/
theorem quotientIfDivides_of_dvd (d n : ℕ) (h : d ∣ n) :
    quotientIfDivides d n = some (n / d) := by
  -- >>> GAP g1 (core): open the definition, then handle each branch of the `if`.
  unfold quotientIfDivides
  by_cases hmod : n % d = 0
  · simp [hmod]
  · exact absurd (Nat.mod_eq_zero_of_dvd h) hmod
  -- <<< GAP g1

/-- `quotientIfDivides_of_dvd` applied to `59 ∣ 30031`, whose witness is 509. -/
theorem quotientIfDivides_of_dvd_witness : quotientIfDivides 59 30031 = some (30031 / 59) :=
  quotientIfDivides_of_dvd 59 30031 ⟨509, by norm_num⟩

end WitnessFunction
