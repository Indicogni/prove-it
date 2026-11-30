---
id: 05-02-ex2m
tier: core
minutes: 8
lesson: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A fork of divisors

`a` divides `b` or `a` divides `c`; also `b` divides `d` and `c` divides `e`. Prove that `a` divides `d` or `a` divides `e`. The case split is supplied. In each case one side of the goal follows from a divisibility chain (`Nat.dvd_trans`, the divisibility chain of lesson 04-04) and the other side may be false, so each case starts with a choice: pick the side you can prove, then prove it.

The file is `chapters/05-connectives/exercises/02-ex2m-a-fork-of-divisors/DivisorForkCore.lean`. The code variant of this item is `05-02-ex2`; do either.

Done when: `./prove check 05-02-ex2m` prints "goal met: pass".
