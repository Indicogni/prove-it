-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecidedSplit
Lesson 05-06, math half of the pair "the decided split": proof by contraposition about
divisibility. To show that 6 dividing `n` makes 3 divide `n`, it is enough to know that when 3
does not divide `n`, 6 does not either. Whether `3` divides `n` can be computed, so `by_cases`
splits with that decision procedure. Compare the axiom line with `UndecidedSplit.lean`, which
has the same proof about arbitrary propositions. It leaves out every other divisor.
-/
namespace DecidedSplit

theorem dvd_of_contrapositive (n : Nat) (h : ¬ 3 ∣ n → ¬ 6 ∣ n) : 6 ∣ n → 3 ∣ n := by
  intro h6 -- @at s1 -- @safe
  by_cases h3 : 3 ∣ n -- @at s2 -- @safe
  · exact h3 -- @at s3 -- @safe
  · exact absurd h6 (h h3) -- @at s4 -- @safe

end DecidedSplit
