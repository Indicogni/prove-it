---
id: 04-04-ex2m
tier: core
minutes: 8
lesson: 04-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A fact used twice

Divisibility on natural numbers chains, and the only library fact you need is `Nat.dvd_trans`: from `a ∣ b` and `b ∣ c` it gives `a ∣ c`.

1. `dvd_both`: from three links `a ∣ b`, `b ∣ c` and `c ∣ d`, prove `a ∣ c ∧ a ∣ d`. The fact `a ∣ c` is needed in both halves, so it is named once: the line `have hac : a ∣ c :=` is supplied. Fill GAP g1 with its proof (a term). Then fill g2: split the pair into its two halves, and use `hac` in each.
2. `dvd_far`: four links, goal `a ∣ e`. The line `suffices had : a ∣ d by` is supplied: it says a proof of `a ∣ d` is enough. Fill g3, inside its block, with the step from `had` to `a ∣ e`. Then fill g4: start it with the checkpoint `show a ∣ d`, then prove `a ∣ d`, the statement that was said to suffice.

The grader checks what each proof proves, not which moves it uses; the named fact, the `suffices` order and the `show` checkpoint are the practice this item is for.

Each theorem has a witness at the end of the file: the theorem applied to concrete numbers, which `./prove check` proves once your proofs are done.

This is the math variant. The code variant, 04-04-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/04-ex2m-a-fact-used-twice/FactUsedTwice.lean`

Done when: `./prove check 04-04-ex2m` prints "goal met: pass".
