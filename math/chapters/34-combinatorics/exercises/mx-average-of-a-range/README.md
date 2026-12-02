---
id: 34-mx
tier: mixed
minutes: 20
lesson: 34-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The average of a range

The numbers 0, 1, …, n − 1 have an average: their sum divided by how many there are. For 0, 1, 2,
3 it is 6 / 4, which is 3 / 2, the midpoint of the first number and the last. The claim is that
this holds for every `n`: the average of `Finset.range n` is `(n − 1) / 2`.

The statement computes in `ℚ`, the rational numbers, so that `/` is exact division: each `i` and
`n` is cast from `ℕ` to `ℚ`, and `n - 1` is a subtraction in `ℚ`. It assumes `hn : 0 < n`.

1. Before you prove anything, decide what the statement would say at `n = 0` without `hn`, and
   whether it would still be true. Write your answer in one line in your `NOTES.md`.
2. Prove `average_range` in GAP `g1`. Mathlib knows the sum of a range of natural numbers in one
   form or another; find the form you need, then move it into `ℚ`.
3. Leave `average_four` as it is: it applies your theorem at `n = 4`, so its hypothesis can hold.

The file is `math/chapters/34-combinatorics/exercises/mx-average-of-a-range/AverageOfRange.lean`.

Done when: `./prove check 34-mx` prints "goal met: pass".
