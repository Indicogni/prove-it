---
id: 04-03-ex2m
tier: core
minutes: 8
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The divisor of a sum

Two facts about divisibility on natural numbers, each stated as an implication. The library facts are `Nat.dvd_antisymm` (two numbers that divide each other are equal) and `Nat.dvd_add` (the divisor of a sum), both new in this lesson; their `#check` cards are in `chapters/04-the-proof-state/demos/LibraryCards.lean`. Each theorem needs one of the two, and you choose which: read the goal, and pick the fact that ends in it. Fill the two GAPs.

1. `eq_of_mutual`: if a divides b and b divides a, then a = b. The two `intro` lines are supplied, so the goal at the GAP is `a = b`, with `hab` and `hba` in the context. Work backward from it with `apply`, read the two goals it leaves, and close each one in its own bullet. A forward term also passes the grader; working backward is the practice this item is for.
2. `dvd_sum_of`: if a divides b and a divides c, then a divides b + c. The two `intro` lines are supplied, so the goal at the GAP is `a ∣ b + c`. Work backward from it with `apply`, put the cursor after your `apply` line and read the two goals, tagged `h₁` and `h₂`. Close each one in its own bullet.

`trivial` is turned off for this item. Each theorem has a witness at the end of the file: the theorem applied to concrete numbers, which `./prove check` proves once your proofs are done.

This is the math variant. The code variant, 04-03-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/03-ex2m-divisor-of-a-sum/DivisorOfSumCore.lean`

Done when: `./prove check 04-03-ex2m` prints "goal met: pass".
