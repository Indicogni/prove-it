---
id: 35-01-ex1
tier: warm-up
minutes: 6
lesson: 35-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Twice the reciprocal

`twoOver` is the sequence 2, 1, 2/3, 1/2, …: the term with index `n` is `2 / (n + 1)`, twice the matching term of the reciprocal sequence. Prove from the chapter's definition `TendsTo` that it tends to 0.

1. Check the worked threshold first, on paper. Take ε = 1/2 and N = 3, a natural number above 1/ε = 2. Is the term with index 3 below 1/2? So does "a natural number above `1 / ε`" still work here?
2. Work backward from `2 / (n + 1) < ε` to the threshold that does work.
3. `twoOver_tendsTo_zero` (GAP `g1`): the statement is locked and the proof is blank. The latency spike's proof, `spikeMean_tendsTo` in the lesson, has the shape you need: a threshold from `exists_nat_gt`, then `div_lt_iff₀` to clear the fraction in the goal and in the promise about `N`.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`.

The grader refuses `Filter.Tendsto` and the best-known lemmas of Mathlib's limit library here; it cannot catch every lemma, so stay away from the library on your own: choosing the threshold is the exercise.

The file is `math/chapters/35-limits/exercises/01-ex1-twice-the-reciprocal/TwiceReciprocal.lean`.

Done when: `./prove check 35-01-ex1` prints "goal met: pass".
