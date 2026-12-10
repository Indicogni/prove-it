---
id: 44-03-ex2
tier: core
minutes: 12
lesson: 44-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Look inside conjunctions

`hyp` from `chapters/44-writing-tactics/examples/SplitAndHyp.lean` closes a goal only with a hypothesis whose type is the goal. After `intro h` on `p ∧ q → q ∧ p`, the only hypothesis is `h : p ∧ q`, and neither half of the goal has that type.

The file supplies `hyp_and`, a tactic that closes the main goal with a hypothesis, or with one half of a hypothesis that is a conjunction `p ∧ q`. It is the skeleton of lesson 44-03, read only: it runs in the main goal's context (`withMainContext`), gets the goal (`getMainGoal`), asks `fromHyp` about each hypothesis (`findDeclM?`), checks the answer against the goal with `isDefEq`, and only then fills the goal (`assign`, `replaceMainGoal []`). When nothing fits, it stops with a message that shows the goal. You write `fromHyp`, the search for one hypothesis. A conjunction hidden behind a name, such as `Both p q`, is not required here; the Stretch's `glue` handles it.

1. In GAP `s1`, the body of `fromHyp decl target`: return `some` of a proof of `target` made from the hypothesis `decl` (the hypothesis itself, or `And.left` or `And.right` of it, built with `mkAppM`), or `none`.
2. In GAPs `g1` and `g2`, prove the two theorems with `split_and` and `hyp_and`, both supplied above.

Read the skeleton before you write: it tells you what `fromHyp` may leave to it (the loop, the check, the filling) and what it may not (the halves).

The course's hidden checks use `hyp_and` on goals you have not seen: a half among other hypotheses, and a half that is itself a conjunction. Your `fromHyp` runs while Lean checks this file.

About 12 minutes.

File: `chapters/44-writing-tactics/exercises/03-ex2-look-inside-conjunctions/HypAnd.lean`

Done when: `./prove check 44-03-ex2` prints "goal met: pass".
