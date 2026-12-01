---
id: 09-01-ex2
tier: core
minutes: 8
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Total over a threshold

A payments service flags every amount above a threshold `t` and reports their total. `totalOver t xs` is the spec: it adds up the amounts in `xs` that are greater than `t`, one at a time. `overLoop t xs acc` is the implementation: one pass over the list, with the running total in an accumulator `acc`.

The file holds `countLoop_eq`, proved in full: the same kind of bridge for a loop that counts. It is your model, but not a template: `countLoop` puts its `if` inside the recursive call, and `overLoop` tests first and calls itself in each branch.

1. Read `countLoop_eq` and say why it needs `generalizing acc` and why it needs `split`.
2. In `overLoop`, how many different recursive calls does the second case contain, and with which accumulators?
3. Prove `overLoop_eq`: the loop, started at any `acc`, ends at `acc + totalOver t xs`. Decide where `ih` can be used: before the `split`, or in each case after it.

The file is `chapters/09-recursion-and-specs/exercises/01-ex2-total-over-a-threshold/OverLoop.lean`.

Done when: `./prove check 09-01-ex2` prints "goal met: pass".
