---
id: 44-03-ex3
tier: stretch
minutes: 25
lesson: 44-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Glue

One tactic, `glue`, for every goal built from `∧` and `→` whose leaves you can read off the hypotheses. It works on the goal list until it is empty, one step at a time:

1. If the main goal is an arrow (after `whnf`), introduce it: `MVarId.intro` takes a name and gives back the new hypothesis and the new goal.
2. If it is a conjunction, split it, as `split_and` does.
3. Otherwise it is a leaf: close it with a hypothesis, or with a part of one taken out of conjunctions at any depth (`And.left`, `And.right`, again and again), unfolding names such as `Both` on the way.
4. If no hypothesis fits a leaf, stop with a message that shows that leaf.

In GAP `s1`, declare the tactic with `syntax "glue" : tactic` and give it its meaning with `elab_rules`. Write the functions it needs in the same gap, above the `elab_rules`. `partial` is not allowed: give each recursive function a `fuel : Nat` argument that goes down by one on each call, and stop with a message when it reaches zero. In GAPs `g1` to `g3`, prove the three theorems with `glue` alone.

This item allows library names you find yourself (`search`): the reference manual and "Metaprogramming in Lean 4" list functions such as `getGoals`. The course's hidden checks use your tactic on deeper goals than the three here.

When it passes, run it in scratch `example`s in the same file on two true statements: modus ponens, `(p → q) → p → q`, and Peirce's law, `((p → q) → p) → p`. Both fail. Write down which failure is the tactic's and which is also the statement's: what step is `glue` missing for the first, and why could no search that builds intuitionistic steps prove the second (lesson 44-03, "The opening question, answered by search")? Then delete the scratch examples. Lesson 44-04 proves Peirce's law another way.

File: `chapters/44-writing-tactics/exercises/03-ex3-glue/Glue.lean`

Done when: `./prove check 44-03-ex3` prints "goal met: pass".
