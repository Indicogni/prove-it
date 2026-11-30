---
id: 05-04-ex2m
tier: core
minutes: 8
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Mutual divisors have the same divisors

If `a` divides `b` and `b` divides `a`, then a number `c` divides `a` exactly when it divides `b`. Prove it.

The first line, `constructor <;> intro h`, is supplied. It splits the equivalence into its two directions and introduces the hypothesis `h` in both, so each bullet starts with `h` in context and one divisibility to show. Close each bullet with one step that chains two divisibilities (`Nat.dvd_trans`, the divisibility chain of lesson 04-04, takes `x ∣ y` and `y ∣ z` and gives `x ∣ z`).

File: `chapters/05-connectives/exercises/04-ex2m-mutual-divisors/MutualDivisorsCore.lean`. Edit only the GAP regions.

Done when: `./prove check 05-04-ex2m` prints "goal met: pass".
