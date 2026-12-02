---
id: 05-02-ex2m
tier: core
minutes: 8
lesson: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which way it divides

`a` and `b` are positive natural numbers, and one of them divides the other: `a ∣ b` or `b ∣ a`. Prove that one is at most the other in the same direction: `a ≤ b` or `b ≤ a`. The case split is supplied. In each case one side of the goal follows from `Nat.le_of_dvd` (a divisor of a positive number is at most it, lesson 04-01) and the other side may be false, so each case starts with a choice: pick the side you can prove, then prove it.

The file is `chapters/05-connectives/exercises/02-ex2m-which-way-it-divides/DivisorOrderCore.lean`. The code variant of this item is `05-02-ex2`; do either.

Done when: `./prove check 05-02-ex2m` prints "goal met: pass".
