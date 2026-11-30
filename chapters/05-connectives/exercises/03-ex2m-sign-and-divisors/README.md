---
id: 05-03-ex2m
tier: core
minutes: 8
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Sign and divisors

Two small facts, each with one impossible situation to rule out.

1. `pos_of_nonzero_case`: an integer `x` is zero or positive, and `x ≠ 0` (read "x is not equal to 0"; it means `¬(x = 0)`). Show `0 < x`. The case split is supplied. In the zero case, the hypotheses clash; in the positive case, the goal is already in front of you.
2. `not_dvd_of_dvd_of_not_dvd`: `a` divides `b` and `a` does not divide `c`. Show that `b` does not divide `c`. The goal is a negation, so the first line, `intro hbc`, is supplied: it assumes `b ∣ c`. Then `Nat.dvd_trans`, the divisibility chain of lesson 04-04, chains `a ∣ b` and `b ∣ c` into `a ∣ c`.

`trivial` is turned off for this item, because it hides which move closes the goal. In the zero case, `contradiction` and `absurd hzero hne` both work; write `exact absurd hzero hne` at least once to see the clash.

The file is `chapters/05-connectives/exercises/03-ex2m-sign-and-divisors/SignAndDivisors.lean`. A code variant of the same skill is `05-03-ex2`; do either.

Done when: `./prove check 05-03-ex2m` prints "goal met: pass".
