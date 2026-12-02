---
id: 33-02-ex1
tier: warm-up
minutes: 5
lesson: 33-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three terms

The file supplies the worked proof from lesson 33-02, `gcd_dvd_combination`: the gcd of `a` and `b` divides every combination `a * x + b * y`. It names the gcd `d` with `set`, records that `d` divides `a` and `d` divides `b`, and builds the sum from two products. Read it, then adapt it.

1. `gcd_dvd_three_terms` (GAP `g1`): the gcd of `a` and `b` also divides `a * x + b * y + a * b * z`. Lean reads the sum as `(a * x + b * y) + a * b * z`, a sum of two parts, so `Nat.dvd_add` takes it apart in one step.
2. The first part is the worked combination. The new part is `a * b * z`, which Lean reads as `(a * b) * z`. From `d ∣ a`, get `d ∣ a * b`, then `d ∣ a * b * z`: the same library fact, used twice.

The GAP must use `set`, because this item practises it. `exact?`, `apply?`, `hint` and `aesop` are turned off. The statement has no hypotheses, so there is nothing to witness.

The file is `math/chapters/33-number-theory/exercises/02-ex1-three-terms/ThreeTerms.lean`.

Done when: `./prove check 33-02-ex1` prints "goal met: pass".
