---
id: 45-02-ex2m
tier: core
minutes: 8
lesson: 45-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Greatest, not only common

A weak specification of the greatest common divisor says only that `g` divides `a` and `b` (`∣` is read "divides", typed `\mid`). An answer that returns 1 meets it for every pair. Write the definition that says "greatest", and prove that it accepts the right answers and rejects the wrong ones.

1. In GAP `s1`, write `IsGcd a b g`: "`g` is a greatest common divisor of `a` and `b`". The definition may use `∣`, numbers and logic. Before you settle on what "greatest" means, try your definition on `0` and `0`: which numbers divide 0, and which of them should count as the greatest?
2. Prove the locked theorems about your definition. `holds_ref`: 6 is the answer for 12 and 18. `kills_m1`, `kills_m2`, `kills_m3`: 2, 3 and 36 are not. `holds_family`: `n` is the answer for `n` and `n`, for every `n`, 0 included. `kills_family`: for `n` above 1, 1 is not the answer for `n` and `n`. `holds_scaled`: `n` is the answer for `2 * n` and `3 * n`. `unique_ref`: 6 is the only answer for 12 and 18. The witnesses `unique_ref_witness` and `exists_gcd` below them apply your theorems and need no work from you.
3. Run `./prove check 45-02-ex2m`. If a theorem will not go through, your definition says something you did not mean: change the definition, not the theorem.

To refute a claim about every common divisor, apply it to one common divisor that breaks it, and let `decide` evaluate the result.

File: `chapters/45-proofs-in-an-ai-world/exercises/02-ex2m-greatest-not-just-common/GreatestDivisor.lean`

Done when: `./prove check 45-02-ex2m` prints "goal met: pass".
