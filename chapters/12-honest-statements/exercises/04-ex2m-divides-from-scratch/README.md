---
id: 12-04-ex2m
tier: core
minutes: 8
lesson: 12-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Divides, from scratch

Lean has `a ∣ b` ("a divides b"). Here you define it yourself, without the symbol, and test your definition on numbers whose answer you already know.

1. In GAP `s1`, write `Divides a b`: "`a` divides `b`". `∃ k, …` is read "there is a `k` such that". The check refuses `∣` in this item.
2. Prove the locked theorems about your definition. `holds_ref`, `holds_zero` and `holds_family` say it holds where it should: 3 divides 12, every number divides 0, and `a` divides every multiple `a * k`. `kills_m1`, `kills_reversed`, `kills_zero_five` and `kills_family` say it fails where it should: 3 does not divide 7, 12 does not divide 3, 0 does not divide 5, and 2 divides no odd number.

To show `Divides` holds, `unfold Divides` and name the `k` with `exists`. To show it fails, `unfold Divides`, `intro h`, open it with `obtain ⟨k, hk⟩ := h`, and let `omega` find the clash. If a theorem will not go through, your definition says something you did not mean: change the definition, not the theorem.

File: `chapters/12-honest-statements/exercises/04-ex2m-divides-from-scratch/DividesDef.lean`

Done when: `./prove check 12-04-ex2m` prints "goal met: pass".
