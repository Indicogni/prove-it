---
id: 44-04-ex2m
tier: core
minutes: 18
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The mul_ac tactic

Multiplication of natural numbers is associative and commutative, so a product depends only on which factors occur, each with how often it occurs: its **multiset** of factors. In the language of algebra, the products of a fixed set of atoms form the **free commutative monoid** on those atoms, and the sorted list of atom indices is a normal form for its elements: two products are equal for every value of the atoms exactly when their normal forms agree. `MulAc.lean` supplies that argument as data: `MulTerm` (products of numbered atoms, with `deriving ToExpr`), its value `MulTerm.denote`, the normal form `MulTerm.atomsOf` (the sorted list of atom indices, repeats kept), the soundness theorem `sound`, the reader `reifyMul` with its atom table `atomIndex`, and `reifySides`, which reads the two sides of an equation with one table.

1. In GAP `s1`, declare the tactic `mul_ac` with `elab`. On a goal `lhs = rhs`, it reads both sides with `reifySides`, compares their normal forms, and proves the goal by applying `sound`, after comparing the proof's type with the goal. On any other goal it stops with `throwError` and a message that shows the goal.
2. In GAP `g1`, prove `rotate` with your tactic.

The check asks that the proof of `rotate` uses `sound`, and refuses a `macro`, a quotation or a call that runs another tactic in your regions. The hidden checks use your tactic on products you have not seen: two to six factors, a repeated factor, factors that are applications such as `f x`, and factors that `intro` made immediately before the tactic runs. Three goals must be refused on the tactic's line: two products of different factors, an inequality, and `x = x` for an integer `x`, where the proof `sound` builds is about natural numbers. Your elaborator runs while Lean checks this file.

On the Mathematics path you met the same idea in `ring` (lesson 31-03) and `abel` (lesson 36-03): both put the two sides into a normal form and compare. Take that as an analogy only; lesson 44-04 says where the plans differ.

About 18 minutes.

File: `chapters/44-writing-tactics/exercises/04-ex2m-the-mul-ac-tactic/MulAc.lean`

Done when: `./prove check 44-04-ex2m` prints "goal met: pass".
