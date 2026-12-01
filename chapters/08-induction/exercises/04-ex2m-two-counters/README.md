---
id: 08-04-ex2m
tier: core
minutes: 8
lesson: 08-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two counters

`climb n a b` runs two counters for `n` rounds, starting at `a` and `b`. Each round the first counter goes up by 1 and the second by 2; at the end, `climb` reports their sum. After `n` rounds the sum has grown by `3 * n`. `TwoCounters.lean` also holds the lesson's `prog_eq`, proved in full.

1. `climb_eq`: from any starting pair, `climb n a b = a + b + 3 * n`. Read the second line of `climb` first: which argument shrinks, and which arguments change in the recursive call? Prove it by induction.
2. `climb_zero`: from 0 and 0, the sum after `n` rounds is `3 * n`. A fresh induction for this case gets stuck. Why? Prove it another way.

Repo path: `chapters/08-induction/exercises/04-ex2m-two-counters/TwoCounters.lean`

Done when: `./prove check 08-04-ex2m` prints "goal met: pass".
