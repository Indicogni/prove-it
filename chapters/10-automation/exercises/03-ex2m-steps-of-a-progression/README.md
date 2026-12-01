---
id: 10-03-ex2m
tier: core
minutes: 8
lesson: 10-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Steps of a progression

A sequence `f` of natural numbers goes up by two at every step: the hypothesis `hf` says `f (n + 1) = f n + 2` for every `n`. The file proves, with `grind`, that three steps from the start add six (`three_steps`). You prove two changed statements.

1. Read `three_steps` and its proof.
2. In GAP `g1`, prove `two_steps_anywhere`: two steps from any `n` add four. One `grind` call is enough. Before you run it, predict: which `f` terms does the goal put on the board, which instances of `hf` can they fire, and what new terms does each instance bring?
3. In GAP `g2`, prove `steps_closed_form`: `k` steps from the start add `2 * k`, for every `k`. This claim is about every `k`, so it needs the induction of chapter 08. Start with `induction k`, then close each of the two goals under its own `·`, using `grind` in the step.

The check requires `grind` in both proofs. The two witnesses apply your theorems to the odd numbers `odds n = 2 * n + 1`, which go up by two at every step; they are supplied.

File: `chapters/10-automation/exercises/03-ex2m-steps-of-a-progression/Progression.lean`

Done when: `./prove check 10-03-ex2m` prints "goal met: pass".
