---
id: 05-06-ex1
tier: warm-up
minutes: 5
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two classical moves

`ClassicalBasics.lean` holds two worked proofs, each followed by a faded proof of the same shape with one line removed.

1. Read `cases_on_p`, a proof by cases: it splits on `p` with `by_cases` and proves the goal in each case. Then finish `cases_on_q`, the same split on `q`: fill the case where `q` fails.
2. Read `not_not_elim`, a proof by contradiction: `apply Classical.byContradiction`, then `intro hnp`, then reach `False`. Then finish `of_contrapositive`, a proof by contraposition of the same shape: after `intro hnq` the goal is `False`, and `h` and `hp` reach it.

Afterwards, run `./prove axioms` on the file. All four theorems list `Classical.choice`: why, when `mt` in lesson 05-06 lists none?

Repo path: `chapters/05-connectives/exercises/06-ex1-three-classical-moves/ClassicalBasics.lean`

Done when: `./prove check 05-06-ex1` prints "goal met: pass".
