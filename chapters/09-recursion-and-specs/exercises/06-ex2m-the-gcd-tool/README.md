---
id: 09-06-ex2m
tier: core
minutes: 8
lesson: 09-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The gcd tool

The gcd tool prints `gcdOfPair p` for every pair `p` it reads, and `gcdOfPair_isGcd` is proved: the printed number meets the divisibility spec `IsGcd` of lesson 09-01. The proof is the three library facts of 09-01, put together with `⟨…⟩`. Change it for two new statements.

1. `gcdOfPair_isGcd_swap`: the same number meets the spec with the two numbers of the pair in the other order. The three parts of the model are all still needed, in a different arrangement.
2. `gcd3_isGcd3`: a new version of the tool reads three numbers `a b c` and prints `gcd3 a b c`, the gcd of `Nat.gcd a b` and `c`. Prove it meets `IsGcd3`, the spec for three numbers. That `gcd3 a b c` divides `a` takes two steps: it divides `Nat.gcd a b`, which divides `a`. Divisibility chains with `Nat.dvd_trans` (lesson 04-04).

The file is `chapters/09-recursion-and-specs/exercises/06-ex2m-the-gcd-tool/GcdTriples.lean`. The code variant of this item is `09-06-ex2`; do either.

Done when: `./prove check 09-06-ex2m` prints "goal met: pass".
