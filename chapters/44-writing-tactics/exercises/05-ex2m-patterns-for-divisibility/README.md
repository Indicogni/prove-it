---
id: 44-05-ex2m
tier: core
minutes: 8
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Patterns for divisibility

`Divides a b` says that `b` is `a` times some natural number: the course's own version of `a ∣ b`, defined here so that `grind` knows nothing about it yet. Two lemmas are proved for you: `divides_mul` (a number divides each of its multiples) and `divides_trans` (divisibility is transitive). `grind` uses neither on its own.

1. Fill the three proof GAPs with `grind` and run `./prove check 44-05-ex2m`. Read what `grind` reports for the chain: it has every hypothesis, and still no step from one to the next.
2. In the `helpers` region, write one `grind_pattern` line for each lemma. A pattern must mention every variable of its lemma, so that a match fixes all of them. One of the two lemmas has no single term that mentions all its variables; `grind_pattern` accepts several terms separated by commas, and fires when all of them are present at once.
3. For `divides_mul`, ask where its instances are needed: is it when a `Divides` statement appears, or when a product appears? Check your choice against `divides_mul_mul`.

The course's hidden checks call `grind` on divisibility facts the file does not state: longer chains, more factors, and a divisor passed through a multiple.

The file is `chapters/44-writing-tactics/exercises/05-ex2m-patterns-for-divisibility/DividesPatterns.lean`.

Done when: `./prove check 44-05-ex2m` prints "goal met: pass".
