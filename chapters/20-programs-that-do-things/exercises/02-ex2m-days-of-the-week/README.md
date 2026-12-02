---
id: 20-02-ex2m
tier: core
minutes: 8
lesson: 20-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Days of the week

A scheduler counts days from a fixed start, day 0, and runs a weekly job on every day with the same weekday. Two day counts fall on the same weekday when they leave the same remainder after division by 7, that is, when they are congruent modulo 7. That is the `==` of `Day`. Congruence is reflexive, symmetric and transitive, so it is an equivalence relation, and the file supplies transitivity, `day_trans`. You prove the other two properties, that the relation is not equality, and what that does to `contains`.

1. `day_refl`: every day is `==` to itself.
2. `day_symm`: if `a == b`, then `b == a`. The file's `day_trans` shows one way to read a `==` hypothesis and goal as statements about remainders.
3. `day_not_lawful`: this `==` can have no `LawfulBEq Day` instance.
4. `day_contains_not_mem`: with this `==`, `contains` and `∈` disagree: some list of days and some day make `contains` say yes while the day is not an element of the list.

A witness, supplied, applies `day_symm` to day 1 and day 8.

The file is `chapters/20-programs-that-do-things/exercises/02-ex2m-days-of-the-week/DayMod7.lean`. A code variant of the same skill is `20-02-ex2`; do either.

Done when: `./prove check 20-02-ex2m` prints "goal met: pass".
