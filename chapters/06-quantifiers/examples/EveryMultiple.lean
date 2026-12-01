-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EveryMultiple
Every multiple of 6 is a multiple of 3. The proof names an arbitrary number and its hypothesis,
then uses one library fact about divisibility. Which number is arbitrary, and which numbers are
fixed?
-/
namespace EveryMultiple

/-- If 6 divides `n`, then 3 divides `n`, for every natural number `n`. -/
theorem six_three : ∀ n : Nat, 6 ∣ n → 3 ∣ n := by
  intro n hn -- @at m1 -- @safe
  exact Nat.dvd_trans (by decide) hn -- @at m2 -- @safe

end EveryMultiple
