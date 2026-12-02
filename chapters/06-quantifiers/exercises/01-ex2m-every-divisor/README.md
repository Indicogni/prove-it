---
id: 06-01-ex2m
tier: core
minutes: 8
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Every divisor is bounded

Every divisor of a positive number `n` is at most `n`, so a positive number has only finitely many divisors. Fill both GAPs.

1. `divisors_bounded`: the goal is `∀ d, d ∣ n → d ≤ n`. Name an arbitrary `d` and its hypothesis, then bound `d` with `Nat.le_of_dvd` (lesson 04-01), using `hn : 0 < n`.
2. `thirty_bound`: every divisor of 30 is at most 30. Do not prove it again: `divisors_bounded` is a function, so apply it to `30` and a proof that 30 is positive. The check asks for `divisors_bounded` in this proof.

`divisors_bounded` has a witness at the end of the file: the theorem at `n := 12`, which `./prove check` proves once your proof is done. `thirty_bound` has no hypotheses, so it needs no witness.

This is the math variant. The code variant, 06-01-ex2, practises the same skill on the share policy; do either.

Repo path: `chapters/06-quantifiers/exercises/01-ex2m-every-divisor/DivisorsBounded.lean`

Done when: `./prove check 06-01-ex2m` prints "goal met: pass".
