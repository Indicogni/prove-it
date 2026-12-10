---
id: 45-02-ex1
tier: warm-up
minutes: 5
lesson: 45-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Kill two wrong scores

A board is a list of scores, and `best` is its top score. The file holds two wrong top scores an agent could return: `bestHead`, the first score on the board, and `bestPlusOne`, one more than the largest score. Each one meets one clause of a scoreboard contract and fails another. A **kill** is a proof that a statement is false for a wrong version; one board where it fails is enough.

1. In GAP `g1`, prove `kill_head`: it is not true that, on every board, every score is at most `bestHead` of the board. Pick a board where the first score is not the largest.
2. In GAP `g2`, prove `kill_plus_one`: it is not true that, on every board with at least one score, `bestPlusOne` of the board is one of the scores. `≠` is read "is not equal to" and `∈` is read "is in".
3. Run `./prove check 45-02-ex1`.

Both statements start with `¬`, so each proof starts with `intro h`: `h` is the claim for every board, and your job is to apply it to one board and reach a contradiction.

File: `chapters/45-proofs-in-an-ai-world/exercises/02-ex1-kill-two-wrong-scores/WrongScores.lean`

Done when: `./prove check 45-02-ex1` prints "goal met: pass".
