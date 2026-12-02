---
id: 05-01-ex2m
tier: core
minutes: 8
lesson: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Paired divisor facts

Two facts about divisors of natural numbers, each with its conditions packed into a conjunction. Fill both GAPs. The library facts you need are `Nat.dvd_add` (a common divisor divides a sum, lesson 04-03) and `Nat.le_of_dvd` (a divisor of a positive number is at most it, lesson 04-01).

1. `sum_paired`: the sum rule is given as two arrows, `add : a ∣ b → a ∣ c → a ∣ b + c`, and you prove it with one paired condition, `a ∣ b ∧ a ∣ c → a ∣ b + c`. The line `intro h` is supplied, so the context holds `h : a ∣ b ∧ a ∣ c`. Take the pair apart, then feed both halves to `add`.
2. `bound_of_triple`: a common divisor `d` of `a` and `b` is at most `a + b` when that sum is positive. The hypothesis `h : d ∣ a ∧ d ∣ b ∧ 0 < a + b` holds three facts; take them out, then combine them with the two library facts.

Each theorem has its own witness at the end of the file: the theorem applied to concrete numbers, which `./prove check` proves once your proofs are done (lesson 05-05 explains why).

This is the math variant. The code variant, 05-01-ex2, practises the same skill on the share policy; do either.

Repo path: `chapters/05-connectives/exercises/01-ex2m-paired-divisor-facts/PairedDivisorCore.lean`

Done when: `./prove check 05-01-ex2m` prints "goal met: pass".
