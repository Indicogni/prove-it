---
id: 31-05-ex3
tier: stretch
minutes: 20
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two classic inequalities

The chapter's Stretch, off the clock. Two inequalities that every analysis course meets, here for two variables.

1. `cauchy_two` (`g1`): the Cauchy–Schwarz inequality for the vectors `(a, b)` and `(c, d)`, `(a * c + b * d) ^ 2 ≤ (a ^ 2 + b ^ 2) * (c ^ 2 + d ^ 2)`. On paper, the difference of the two sides is one square (Lagrange's identity). Find it, then hand it to a tactic.
2. `hm_le_am` (`g2`): for positive `x` and `y`, the harmonic mean `2 / (1 / x + 1 / y)` is at most the arithmetic mean `(x + y) / 2`. Plan it in three moves: turn the comparison of two fractions into a comparison of products (a library lemma about `a / b ≤ c / d` with positive denominators does this), clear the remaining denominators, then finish with a square handed to a tactic.

This item allows library names. Lesson 31-04's guards matter in `g2`: every denominator must be shown positive or nonzero before it can be cleared. Statements may use `^`, but your own proof lines cannot write it yet (the checker refuses it): write a square as `x * x`, or pass `sq_nonneg (…)` as a term.

The file is `math/chapters/31-numbers-and-casts/exercises/05-ex3-two-classic-inequalities/ClassicInequalities.lean`.

Done when: `./prove check 31-05-ex3` prints "goal met: pass".
