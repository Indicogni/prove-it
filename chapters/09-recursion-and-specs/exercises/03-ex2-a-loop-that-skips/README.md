---
id: 09-03-ex2
tier: core
minutes: 8
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A loop that skips

`StepLoop.lean` starts with the counting loop of lesson 09-03, complete: the decrease lemma `steps_left_shrink`, the definition `sumFrom` with `termination_by n - i`, and `sumFrom_self`, proved through the equation with `rw` and `split`. This is your model.

`countStep k i n` is a changed loop: its counter jumps from `i` to `i + k + 1`, skipping `k` numbers each time, and it counts how many of the numbers it visits are below `n`. Its measure is again `n - i`.

1. `skip_shrinks` (GAP g1): the steps left shrink when the counter jumps. `countStep`'s `decreasing_by` applies this lemma. Adapt `steps_left_shrink`.
2. `countStep_past` (GAP g2): once the counter is at or past the bound, the loop counts nothing. Adapt `sumFrom_self`: which case now needs the hypothesis `h`?

`countStep` is defined by well-founded recursion, like the model, so a proof about it goes through its equation.

Repo path: `chapters/09-recursion-and-specs/exercises/03-ex2-a-loop-that-skips/StepLoop.lean`

Done when: `./prove check 09-03-ex2` prints "goal met: pass".
