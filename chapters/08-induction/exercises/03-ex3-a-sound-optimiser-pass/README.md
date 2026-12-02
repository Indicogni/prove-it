---
id: 08-03-ex3
tier: stretch
minutes: 15
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A sound optimiser pass

This item is off the clock. Gate 07 proved rewrite rules of a peephole optimiser sound one at a time: each rule keeps the value of the expression it rewrites. A real optimiser runs a **pass**: it applies a rule at every node of the tree, starting at the leaves. `simplify step e` in `SoundPass.lean` is that pass. It rewrites both children of a node first, then applies `step` to the node built from the results. Does a pass keep the value of every expression when its rule does? An expression tree is an inductive type with two children per sum and per product, so the proof is the induction of lesson 08-03: one hypothesis per child.

1. `eval_distribStep`: rule A2 of gate 07 at the root, `a * (b + c) ⇒ a * b + a * c`, keeps the value. `distribStep` has one row for each shape of expression, so split `e` into its shapes with `cases`, and inside the product split the right operand too. Four of the five shapes are left unchanged, and both sides compute to the same number. In the one shape the rule rewrites, a `show` line can state the goal about numbers, and one library equation from lesson 07-02 finishes.
2. `eval_simplify`: if `step` keeps the value at the root (the hypothesis `hstep`), the whole pass keeps the value. Induct on `e`. In each case, open `simplify` once with `rw`, use `hstep` on the node it builds, open `Expr.eval`, and use the hypothesis of each child.
3. `eval_expand` is supplied: the two theorems together prove that the pass applying rule A2 everywhere keeps the value of every expression.

Before you write the `add` case of step 2, predict the goal after `rw [simplify, hstep]`: which `simplify` calls are left, and where?

The file is `chapters/08-induction/exercises/03-ex3-a-sound-optimiser-pass/SoundPass.lean`. Edit only the GAP regions.

Done when: `./prove check 08-03-ex3` prints "goal met: pass".
