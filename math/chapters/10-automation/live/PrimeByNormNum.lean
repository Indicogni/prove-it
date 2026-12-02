-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib

/-!
# PrimeByNormNum
The two prime claims at which core `decide` stops at the recursion limit in lesson 10-02
(`chapters/10-automation/demos/DecideLimit.lean`): 221 is not prime (it is `13 * 17`), and 173
is prime. Mathlib's `Nat.Prime` is not the course's bounded-check `Prime`, and Mathlib's
`norm_num` (lesson 31-03) settles both claims. Live link from 10-02's `:::from-math` fold;
optional and ungraded.
-/
namespace PrimeByNormNum

/-- 221 is not prime. -/
theorem not_prime_221 : ¬ Nat.Prime 221 := by
  norm_num

/-- 173 is prime. -/
theorem prime_173 : Nat.Prime 173 := by
  norm_num

end PrimeByNormNum
