---
id: 04-04-ex2m
tier: core
minutes: 8
lesson: 04-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A fact used twice

Two facts about divisibility on natural numbers. The library facts are `Nat.dvd_trans` (from `a ∣ b` and `b ∣ c`, `a ∣ c`), `Nat.le_of_dvd` (a divisor of a positive number is at most it) and `Nat.dvd_antisymm` (two numbers that divide each other are equal); their `#check` cards are in `chapters/04-the-proof-state/demos/LibraryCards.lean`.

1. `dvd_and_le`: from `0 < c`, `a ∣ b` and `b ∣ c`, prove `a ∣ c ∧ a ≤ c`. The fact `a ∣ c` is needed in both halves, so it is named once: the line `have hac : a ∣ c :=` is supplied. Fill GAP g1 with its proof (a term). Then fill g2: split the pair into its two halves, and use `hac` in each.
2. `cycle_eq`: `a ∣ b`, `b ∣ c` and `c ∣ a`, a cycle; the goal is `a = b`. The line `suffices hba : b ∣ a by` is supplied: it says a proof of `b ∣ a` is enough. Fill g3, inside its block, with the step from `hba` to `a = b`. Then fill g4: start it with the checkpoint `show b ∣ a`, then prove `b ∣ a`, the statement that was said to suffice.

The grader checks what each proof proves, not which moves it uses; the named fact, the `suffices` order and the `show` checkpoint are the practice this item is for.

Each theorem has a witness at the end of the file: the theorem applied to concrete numbers, which `./prove check` proves once your proofs are done.

This is the math variant. The code variant, 04-04-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/04-ex2m-a-fact-used-twice/FactUsedTwice.lean`

Done when: `./prove check 04-04-ex2m` prints "goal met: pass".
