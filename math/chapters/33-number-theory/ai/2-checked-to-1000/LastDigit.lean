-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.IntervalCases
/-!
# LastDigit
AI item 33-ai2. The claim: the fifth power of a number ends in the same digit as the number.
The last digit of `n` is `n % 10`, so the claim is `n ^ 5 % 10 = n % 10` for every `n`. The file
states it once, for every natural number.
-/
namespace LastDigit

/-- The claim: the fifth power of any natural number ends in the same digit as the number. -/
-- >>> GAP g1 (ai): paste the assistant's theorem over this region, run the check, then fix.
theorem pow_five_mod_ten (n : ℕ) : n ^ 5 % 10 = n % 10 := by
  sorry -- GAP
-- <<< GAP g1

end LastDigit
