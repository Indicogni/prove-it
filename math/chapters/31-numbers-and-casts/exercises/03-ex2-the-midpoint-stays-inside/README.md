---
id: 31-03-ex2
tier: core
minutes: 8
lesson: 31-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The midpoint stays inside

A binary search keeps a range from `lo` to `hi` and probes a point in the middle. If the probe could land outside the range, the search would be wrong. This file states that it cannot, once over the real numbers, where `/` is exact, and once over the natural numbers, where `/` rounds down. Then two facts about the half gap. Every proof is yours.

1. `mid_between` (GAP `g1`): over ℝ, the mean of `lo` and `hi` lies between them, given `lo ≤ hi`. The goal is an "and" of two inequalities: split it first, with the tactic from lesson 04-02, then prove each half.
2. `mid_between_nat` (GAP `g2`): the same claim over ℕ. Ask which tool knows how `/` rounds on natural numbers.
3. `mid_dist` (GAP `g3`): the distance from `lo` to the mean is half the gap. There is no hypothesis.
4. `half_gap_pos` (GAP `g4`): when `lo < hi`, half the gap is positive.

The last three theorems are supplied. Each applies one of yours to numbers, to show that its hypothesis can hold; they pass once your proofs do.

The file is `math/chapters/31-numbers-and-casts/exercises/03-ex2-the-midpoint-stays-inside/MidpointBounds.lean`.

Done when: `./prove check 31-03-ex2` prints "goal met: pass".
