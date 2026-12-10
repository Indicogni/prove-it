---
id: 31-04-ex2
tier: core
minutes: 8
lesson: 31-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The average of nothing

A service reports its average latency: the times of `count` requests add up to `total` milliseconds, and the average is `average total count`, the rational number `total / count`. In lesson 12-03 the same average over natural numbers rounded down and returned 0 for an empty list. Here it is exact, and the empty case is still there. Prove four facts about it, each from a blank proof.

1. `average_mul` (GAP `g1`): with at least one request, the average times the count is the total. The guard `h` is about the natural number `count`; the denominator is its cast `↑count`, a rational number.
2. `average_zero` (GAP `g2`): with no requests, the average is `0`.
3. `average_mul_needs_guard` (GAP `g3`): the law of step 1 without its guard is false. Find an input where it fails, and let Lean evaluate both sides there.
4. `half_even` (GAP `g4`): when `n` is even, half of `n` computed in `ℕ` and then cast to `ℚ` is the exact half `n / 2`. Use `qify` with the evenness fact `h`, as 31-04's `mid_eq_mean` does: a cast of a division in `ℕ` is the division in `ℚ` only when the divisor divides, and `qify [h]` is told that it does. The check requires `qify` in this proof, so a proof without it is refused even if it closes the goal.

`aesop`, `exact?`, `apply?` and `hint` are turned off.

The file is `math/chapters/31-numbers-and-casts/exercises/04-ex2-the-average-of-nothing/Average.lean`.

Done when: `./prove check 31-04-ex2` prints "goal met: pass".
