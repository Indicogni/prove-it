---
id: 10-02-ex2m
tier: core
minutes: 8
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Is 187 prime?

`PrimeOrNot.lean` defines `Prime` as in lesson 10-02: at least 2, and no `m` with `2 ≤ m < p` divides `p`. The worked theorem `not_prime_91` unfolds the definition and lets `decide` evaluate every check.

1. `not_prime_187`: the changed statement, 187 is not prime. Copy the proof of `not_prime_91` into the GAP first and read what Lean says. Then write a proof that does not ask Lean to evaluate every check: find a divisor of 187 yourself, on paper, and name it.
2. `prime_101`: 101 is prime. Here every check has to pass, so no single divisor can prove it. Ask a decider.

Write both proofs inside the GAPs; the statements are locked.

Repo path: `chapters/10-automation/exercises/02-ex2m-is-187-prime/PrimeOrNot.lean`

Done when: `./prove check 10-02-ex2m` prints "goal met: pass".
