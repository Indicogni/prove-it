---
id: 08-06-ex2m
tier: core
minutes: 8
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Even plus even

`ev_double` in the file is the lesson's worked proof by rule induction: `induction h with`, one case per rule, and an induction hypothesis `ih` in the `add_two` case.

1. `ev_add`: if `m` and `n` are even by the rules, so is `m + n`. You hold two proofs, `hm` and `hn`. Choose which one to induct on: try one and read the base case. One choice gives a base case that closes at once; the other needs a rewrite first, because `+` takes apart the number on its right.
2. In the base case, compare the goal with the hypotheses. In the step case, the goal is `Ev` of a number with `+ 2` inside it, and `ih` is about a smaller number. Which rule concludes a goal of that shape?

The file ends with a witness: `ev_add` applied to derivations of `Ev 2` and `Ev 4`, which `./prove check` proves once your proof is done.

The file is `chapters/08-induction/exercises/06-ex2m-even-plus-even/EvAdd.lean`. A code variant of the same skill is `08-06-ex2`; do either.

Done when: `./prove check 08-06-ex2m` prints "goal met: pass".
