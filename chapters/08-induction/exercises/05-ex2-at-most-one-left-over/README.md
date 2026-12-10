---
id: 08-05-ex2
tier: core
minutes: 8
lesson: 08-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# At most one left over

`pairs xs` takes elements from the front of `xs` two at a time and counts the pairs. `pairs_le` says the pairs never use more elements than the list has. It is proved for you as in the lesson, with `fun_induction pairs xs` followed by one `case` block per case: one case per equation of `pairs`, and in the last case a hypothesis about `rest`, the list two elements shorter.

1. Read `pairs_le` and put the cursor at the start of each case to see its goal and its hypothesis.
2. Prove `pairs_tight`: at most one element is left over, `length xs ≤ 2 * pairs xs + 1`. The statement changed; the shape of the proof did not.
3. Write it in the other form the lesson names: `fun_induction pairs xs with`, then one alternative per case, `| case1 => …`, each with its variables and its hypothesis named after the case name, as `induction … with` does (08-01). Put the cursor after `fun_induction pairs xs with` first and read the case names and the goals in the Infoview; for each case, say what arithmetic is left after `rw [length]` before you hand it to `omega`. `pairs_le` and `pairs_tight` leave different inequalities in the same case.

The file is `chapters/08-induction/exercises/05-ex2-at-most-one-left-over/PairsTight.lean`.

Done when: `./prove check 08-05-ex2` prints "goal met: pass".
