---
id: 35-01-ex2
tier: core
minutes: 15
lesson: 35-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pick the threshold

`fracSeq` is the sequence 1/3, 3/4, 1, 7/6, …: the term with index `n` is `(2 * n + 1) / (n + 3)`. Prove from the chapter's definition `TendsTo` that it tends to 2: `fracSeq_tendsTo_two` (GAP `g1`), from a blank proof. You may state lemmas of your own in the `helpers` region.

Here the terms sit below 2, so the distance is 2 − fracSeq n; `abs_sub_lt_iff` (the 35-01 card) handles that, or `abs_sub_comm`, which turns a distance around.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`.

The grader refuses `Filter.Tendsto` and the best-known lemmas of Mathlib's limit library here; it cannot catch every lemma, so stay away from the library on your own: choosing the threshold is the exercise.

The file is `math/chapters/35-limits/exercises/01-ex2-pick-the-threshold/PickTheThreshold.lean`.

Done when: `./prove check 35-01-ex2` prints "goal met: pass".
