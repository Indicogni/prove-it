---
id: 11-05-ex1
tier: warm-up
minutes: 5
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Carry the exact value

A counter starts at 1 and moves up 3 at a time: `steps3 n` is its value after `n` moves (1, 4, 7, 10, …). The claim is that it never shows 3. An induction on that claim alone gets stuck, as the ticket machine did in lesson 11-01: the hypothesis `steps3 k ≠ 3` allows `steps3 k = 0`, and 0 + 3 is 3. So prove more first.

1. `steps3_eq`: the counter's exact value is `3 * n + 1`. The induction and the `zero` case are supplied. In the `succ` case (GAP g1), open one step of `steps3` so that the goal mentions `steps3 k`, the term `ih` talks about. Then arithmetic finishes it.
2. `steps3_ne_three` (GAP g2): put `steps3_eq n` in the context, then let `omega` compare.

The file is `chapters/11-stuck/exercises/05-ex1-carry-the-exact-value/StepsOfThree.lean`.

Done when: `./prove check 11-05-ex1` prints "goal met: pass".
