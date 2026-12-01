---
id: 06-01-ex2m
tier: core
minutes: 8
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Every multiple of a multiple

If `a` divides `b`, then every multiple of `b` is a multiple of `a`. Fill both GAPs.

1. `multiples_of_multiple`: the goal is `∀ n, b ∣ n → a ∣ n`. Name an arbitrary `n` and its hypothesis, then chain the two divisibilities with `Nat.dvd_trans` (lesson 03-04).
2. `twelve_three`: every multiple of 12 is a multiple of 3. Do not prove it again: `multiples_of_multiple` is a function, so apply it to `3`, `12` and a proof that 3 divides 12. The check asks for `multiples_of_multiple` in this proof.

`multiples_of_multiple` has a witness at the end of the file: the theorem at `a := 2`, `b := 4`, which `./prove check` proves once your proof is done. `twelve_three` has no hypotheses, so it needs no witness.

This is the math variant. The code variant, 06-01-ex2, practises the same skill on the share policy; do either.

Repo path: `chapters/06-quantifiers/exercises/01-ex2m-every-multiple/MultiplesChain.lean`

Done when: `./prove check 06-01-ex2m` prints "goal met: pass".
