-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddCounterexample
A claim about every odd number: none of them is a multiple of 3. The theorem says the claim is
false. Which single number refutes it, and where in the proof is that number chosen?
-/
namespace OddCounterexample

/-- Not every odd number fails to be a multiple of 3. -/
theorem odd_multiple_of_three : ¬ ∀ n : Nat, n % 2 = 1 → ¬ n % 3 = 0 := by
  intro h -- @at c1 -- @safe
  exact h 9 (by decide) (by decide) -- @at c2 -- @safe

/-- Not every natural number is below 50. Which value breaks the claim? -/
theorem not_all_below_fifty : ¬ ∀ n : Nat, n < 50 := by
  intro h -- @at d1 -- @safe
  exact absurd (h 50) (by decide) -- @at d2 -- @safe

end OddCounterexample
