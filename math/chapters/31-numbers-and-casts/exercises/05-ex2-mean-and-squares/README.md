---
id: 31-05-ex2
tier: core
minutes: 8
lesson: 31-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The mean and the squares

Three statements over ℝ, with blank proofs.

1. `mean_sq` (`g1`): the product of two numbers is at most the square of their mean, `a * b ≤ ((a + b) / 2) ^ 2`. This is the two-square inequality of lesson 31-05 in a second form, with the mean in it. Expand both sides on paper and find the square that is never negative and makes the difference.
2. `three_squares` (`g2`): `a * b + b * c + c * a ≤ a ^ 2 + b ^ 2 + c ^ 2`. On paper, twice the difference of the two sides is a sum of three squares. Which three?
3. `budget_scale` (`g3`): the latency budget, with 1 ms of overhead added on both sides. `n` is a count, a natural number cast into `ℝ`: from `t ≤ b`, conclude `n * t + 1 ≤ n * b + 1`.

The squares you need may have to be handed to the tactic (this item allows library names). Statements may use `^`, but your own proof lines cannot write it yet (the checker refuses it): write a square as `x * x`, or pass `sq_nonneg (…)` as a term.

The file is `math/chapters/31-numbers-and-casts/exercises/05-ex2-mean-and-squares/MeanSquares.lean`.

Done when: `./prove check 31-05-ex2` prints "goal met: pass".
