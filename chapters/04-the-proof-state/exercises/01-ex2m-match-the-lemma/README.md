---
id: 04-01-ex2m
tier: core
minutes: 8
lesson: 04-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Match the lemma

Three goals about natural numbers (`m ∣ n` is read "m divides n", typed `\mid`). Three library facts are available: `Nat.dvd_refl`, which says every number divides itself; `Nat.dvd_trans`, which joins `a ∣ b` and `b ∣ c` into `a ∣ c` (both from lesson 03-04); and `Nat.le_of_dvd`, new in this lesson, which says a divisor of a positive number is at most that number. Their `#check` cards are in `chapters/04-the-proof-state/demos/LibraryCards.lean`. Fill the three GAPs.

1. `dvd_self_of`: the context holds one object, `a : Nat`, and no hypotheses. Match the goal with a library fact.
2. `dvd_link_of`: two links, `hab : a ∣ b` and `hbc : b ∣ c`. Join them into the goal.
3. `le_of_dvd_of_dvd`: the goal is `m ≤ c`, an inequality. Find the library fact that ends in one. It takes a fact the context does not hold yet; build that fact inside the same line, from the inside out.

Each answer is one `exact` line. Read the proof state before each one: which names are objects (numbers), which are hypotheses (facts about them), and what is the goal?

`dvd_link_of` and `le_of_dvd_of_dvd` each have a witness at the end of the file, as in 04-01-ex1: the theorem applied to concrete numbers, where `decide` checks each hypothesis, so that the hypotheses are known to hold together. `dvd_self_of` has no hypotheses, so it needs no witness.

This is the math variant. The code variant, 04-01-ex2, practises the same skill on the share service; do either.

Repo path: `chapters/04-the-proof-state/exercises/01-ex2m-match-the-lemma/MatchTheLemma.lean`

Done when: `./prove check 04-01-ex2m` prints "goal met: pass".
