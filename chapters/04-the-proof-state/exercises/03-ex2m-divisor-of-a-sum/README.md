---
id: 04-03-ex2m
tier: core
minutes: 8
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The divisor of a sum

Two facts about divisibility on natural numbers, each stated as an implication. The library facts are `Nat.dvd_trans` (a chain of two divisors, lesson 03-04) and `Nat.dvd_add` (the divisor of a sum, this lesson). Fill the three GAPs.

1. `dvd_of_links`: if a divides b and b divides c, then a divides c. The two `intro` lines are supplied, so the goal at the GAP is `a ∣ c`, with `hab` and `hbc` in the context. Work backward from it with `apply Nat.dvd_trans hab`, which names the middle number `b` at once (lesson 04-03), and close what is left with a hypothesis. A forward term such as `exact Nat.dvd_trans hab hbc` also passes the grader; working backward is the practice this item is for.
2. `dvd_sum_of`: if a divides b and a divides c, then a divides b + c. The two `intro` lines and `apply Nat.dvd_add` are supplied. Put the cursor after the `apply` line and read the two goals, tagged `h₁` and `h₂`. Close each one in its own bullet.

`trivial` is turned off for this item. Each theorem has a witness at the end of the file: the theorem applied to concrete numbers, which `./prove check` proves once your proofs are done.

This is the math variant. The code variant, 04-03-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/03-ex2m-divisor-of-a-sum/DivisorOfSumCore.lean`

Done when: `./prove check 04-03-ex2m` prints "goal met: pass".
