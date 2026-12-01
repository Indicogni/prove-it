---
id: 10-01-ex2m
tier: core
minutes: 8
lesson: 10-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Parity by simp

`parity n` is the remainder of `n` on division by 2, computed by stepping down by 2. The file tags two lemmas `@[simp]`: stepping down by 2 keeps the parity, and `2 * (k + 1) = 2 * k + 2`. It then proves `parity_two_mul`, every even number `2 * k` has parity 0, by induction, and tags that too.

1. `parity_two_mul_add_one` (GAP g1): every odd number `2 * k + 1` has parity 1. The `@[simp]` tag is already on the line. Copy the proof of `parity_two_mul` into the GAP unchanged. Before you run it, predict: does the successor step still close, now that the number is `2 * (k + 1) + 1`? Run it, then say in one sentence why `parity_add_two` can fire on that number: which tagged lemma rewrites it first, and into what shape?
2. `parity_odd_add_even` (GAP g2): an odd number and an even number have parities that add up to 1. Close it with one `simp` call, using the two tagged parity lemmas.

`parity_odd_add_even` must be a single tactic; `./prove check` says so if yours has more.

This is the math variant. The code variant, 10-01-ex2, practises the same skill on retry schedules; do either.

Repo path: `chapters/10-automation/exercises/01-ex2m-parity-by-simp/ParityStep.lean`

Done when: `./prove check 10-01-ex2m` prints "goal met: pass".
