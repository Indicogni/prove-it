---
id: 45-04-ex1
tier: warm-up
minutes: 5
lesson: 45-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Skeleton first

The file is a skeleton of the scoreboard, one step from finished. A board is a list of scores, `List Nat`, and `best` is the top score: the largest score, 0 for an empty board. Two lemmas are stated and proved for you:

- `le_best`: every score on the board is at most `best xs`;
- `best_mem`: on a board with a score (`h : xs ≠ []`, read "`xs` is not equal to the empty list"), `best xs` is one of the scores (`∈` is read "is in").

The main theorem, `best_is_top`, puts them together in another shape: every score is at most the top score, and some score on the board is the top score (`∃ y ∈ xs, y = best xs`, read "there is a `y` in `xs` with `y = best xs`"). Its proof is yours.

1. Prove `best_is_top` inside GAP `g1`, from the two lemmas, in place of `sorry -- GAP` (keep the `>>>` and `<<<` lines). Its goal is an "and" of two facts; build each one from a lemma applied to the right arguments. The check requires that your proof cite both lemmas by name: that citation is the step that checks the plan of a skeleton.
2. Run the check. The witness at the end of the file applies `best_is_top` to the board `[3, 7, 5]`, so its hypothesis can hold; it is written for you.

The file is `chapters/45-proofs-in-an-ai-world/exercises/04-ex1-skeleton-first/TopScoreSkeleton.lean`.

Done when: `./prove check 45-04-ex1` prints "goal met: pass".
