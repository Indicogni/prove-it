---
id: 40-mx
tier: mixed
minutes: 12
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A running total

The sensor service sums each batch of readings on a small device. The batch is a `Vec Nat n`, a vector whose length is part of its type. `Vec.sum` is the definition everyone reads: the first reading plus the sum of the rest. The device runs `Vec.sumAcc` instead, a loop that carries a running total `acc` from reading to reading, so that it never waits for the end of the batch. The `#eval` in the file runs it on four readings.

1. Prove `sumAcc_eq`: started from any running total `acc`, the loop returns `acc` plus the sum of the batch.
2. Prove `sumAcc_zero`: started from 0, the loop returns the sum.
3. If a proof gets stuck, ask which value changes from one step of the loop to the next, and what your induction hypothesis says about it. You may add lemmas of your own in the `helpers` region.

File: `chapters/40-dependent-types/exercises/mx-a-running-total/RunningTotal.lean`

Done when: `./prove check 40-mx` prints "goal met: pass".
