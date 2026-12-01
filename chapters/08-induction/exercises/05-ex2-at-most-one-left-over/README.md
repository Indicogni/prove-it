---
id: 08-05-ex2
tier: core
minutes: 8
lesson: 08-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# At most one left over

`pairs xs` takes elements from the front of `xs` two at a time and counts the pairs. `pairs_le` says the pairs never use more elements than the list has. It is proved for you, with `fun_induction pairs xs`: one case per equation of `pairs`, and in the last case a hypothesis about `rest`, the list two elements shorter.

1. Read `pairs_le` and put the cursor at the start of each case to see its goal and its hypothesis.
2. Prove `pairs_tight`: at most one element is left over, `length xs ≤ 2 * pairs xs + 1`. The statement changed; the shape of the proof did not.

The file is `chapters/08-induction/exercises/05-ex2-at-most-one-left-over/PairsTight.lean`.

Done when: `./prove check 08-05-ex2` prints "goal met: pass".
