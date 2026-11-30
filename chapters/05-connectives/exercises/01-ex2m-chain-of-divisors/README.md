---
id: 05-01-ex2m
tier: core
minutes: 8
lesson: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A chain of divisors

Divisibility on natural numbers is transitive: if a divides b and b divides c, then a divides c. Fill both GAPs. The only library fact you need is `Nat.dvd_trans`, the divisibility chain of lesson 04-04.

1. `dvd_chain_paired`: the step rule is given as two arrows, `step : a ∣ b → b ∣ c → a ∣ c`, and you prove it with one paired condition, `a ∣ b ∧ b ∣ c → a ∣ c`. The line `intro h` is supplied, so the context holds `h : a ∣ b ∧ b ∣ c`. Take the pair apart, then feed both halves to `step`.
2. `dvd_chain_four`: a chain of four numbers. The hypothesis `h : a ∣ b ∧ b ∣ c ∧ c ∣ d` holds three facts; take them out, then chain them twice to reach `a ∣ d`.

Each theorem has its own witness at the end of the file: the theorem applied to concrete numbers, which `./prove check` proves once your proofs are done (lesson 05-05 explains why).

This is the math variant. The code variant, 05-01-ex2, practises the same skill on the share policy; do either.

Repo path: `chapters/05-connectives/exercises/01-ex2m-chain-of-divisors/DivisorChainCore.lean`

Done when: `./prove check 05-01-ex2m` prints "goal met: pass".
