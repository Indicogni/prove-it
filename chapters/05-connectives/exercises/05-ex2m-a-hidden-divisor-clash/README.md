---
id: 05-05-ex2m
tier: core
minutes: 8
lesson: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A hidden divisor clash

Two facts about a natural number `n`: `n` divides 3, and 2 divides `n`. Each looks harmless. Together they say nothing about any number, because no number satisfies both.

1. Prove `dvd_three_clash`: the two facts give `False`. Divisibility chains: `Nat.dvd_trans`, the divisibility chain of lesson 04-04, turns `a ∣ b` and `b ∣ c` into `a ∣ c`. The chain ends in a closed fact about 2 and 3, and `decide` settles whether it holds.
2. The clash came from pinning the multiple at 3. The corrected theorem, `two_dvd_of_dvd`, lets it vary: if `n` divides `m` and 2 divides `n`, then 2 divides `m`. It is proved for you. Finish its witness, `two_dvd_of_dvd_witness`. Its statement is the conclusion `2 ∣ m` with the values put in, `2 ∣ 12`. The line `apply two_dvd_of_dvd 4 12` is supplied, so the check applies the theorem at `n := 4`, `m := 12`; you prove each hypothesis that remains, one GAP per hypothesis. Put the cursor in each GAP to see that hypothesis after the substitution, and close it with `decide`, as in lesson 05-05.

File: `chapters/05-connectives/exercises/05-ex2m-a-hidden-divisor-clash/DivisorClash.lean`

Done when: `./prove check 05-05-ex2m` prints "goal met: pass".
