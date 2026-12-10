---
id: 43-01-ex1
tier: warm-up
minutes: 5
lesson: 43-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Unwrap the sugar

`Sugar.lean` states three facts with notation you have used since the spine. Lesson 43-01 showed what each notation stands for: `a ≠ b` is `Ne a b`, which unfolds to `a = b → False`; `¬ P` is `Not P`, which unfolds to `P → False`; `if … then … else` is the function `ite`. Each proof starts from that term, not from the text.

1. `ne_flip`: if `a` differs from `b`, then `b` differs from `a`. Before you write anything, find the two arrows: one in the goal, one in the hypothesis `h`. An arrow in the goal is something to introduce; an arrow in a hypothesis is a function you can `apply` to the goal `False`. Use both, then finish.
2. `three_not_dvd`: three does not divide thirteen. Introduce the hypothesis that `¬` hides, then finish.
3. `clamp_eq_ite`: the clamp of chapter 00 equals two nested `ite`s. Before you write anything, compare the two sides as terms, remembering that `if … then … else` is `ite`.

`omega` alone would close the first two without using any arrow, and that skips the point, so this item asks for `intro` and `apply` in `ne_flip` and `intro` in `three_not_dvd`. The file also holds `ne_flip_witness`, which applies `ne_flip` to 1 and 2; do not change it.

File: `chapters/43-macros/exercises/01-ex1-unwrap-the-sugar/Sugar.lean`

Done when: `./prove check 43-01-ex1` prints "goal met: pass".
