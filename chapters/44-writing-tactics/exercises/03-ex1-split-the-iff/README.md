---
id: 44-03-ex1
tier: warm-up
minutes: 5
lesson: 44-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Split the iff

`split_and` from `chapters/44-writing-tactics/examples/SplitAndHyp.lean` replaces a goal `A ∧ B` by two goals. Write its twin for `↔` (read "if and only if", typed `\iff`).

1. In GAP `s1`, declare the tactic `split_iff`. On a goal `a ↔ b` it makes two new goals: `a → b` with the name `mp`, and `b → a` with the name `mpr`, in that order. It fills the old goal with `Iff.intro` applied to the two new holes, and puts the two holes on the goal list. Look at the goal after `whnf`, as `split_and` does.
2. `mkArrow a b` builds the type `a → b`.
3. On any other goal, stop with a message that says what the tactic expected and shows the goal.
4. In GAPs `g1` and `g2`, prove the two theorems: your tactic, then one bullet per new goal.

The course's hidden checks use your tactic on `↔` goals you have not seen, and close the new goals by name (`case mpr => …`), so the names matter. Your elaborator runs while Lean checks this file.

File: `chapters/44-writing-tactics/exercises/03-ex1-split-the-iff/SplitIff.lean`

Done when: `./prove check 44-03-ex1` prints "goal met: pass".
