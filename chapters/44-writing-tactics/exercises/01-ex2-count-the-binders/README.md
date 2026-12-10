---
id: 44-01-ex2
tier: core
minutes: 8
lesson: 44-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the binders

A tactic that runs `intro` until nothing is left to introduce needs to know how far that goes. Write `hypCount`: the number of binders in front of a statement's conclusion. In the tree of lesson 44-01, that is the length of the chain of `Expr.forallE` nodes that starts at the root. Each `∀` and each `→` is one of them.

1. Before you write anything: the hook's statement, `∀ (p q : Prop), p ∧ q → q ∧ p`, has one hypothesis, `p ∧ q`. Yet the right answer for it is 3, not 1. Write down why, from the tree in the lesson.
2. In `HypCount.lean`, replace the `sorry` with `match e with` and two rows. For an `Expr.forallE`, decide which of its parts the count goes on in: the binder type or the body. Any other node is the conclusion, and counts 0.
3. Keep the header line as it is and write the rows under `match e with`, with each recursive call on a piece of `e`.
4. Try it in your editor first, as `GoalAsData.lean` does: `getConstInfo ``Nat.dvd_trans`, then `logInfo m!"{hypCount info.type}"`. Delete those lines before you check: they are outside the GAP.

The hidden checks include a statement whose hypothesis is itself a `∀`, and a conjunction whose left side is a `∀`. Neither of those inner `∀`s is in front of the conclusion.

File: `chapters/44-writing-tactics/exercises/01-ex2-count-the-binders/HypCount.lean`

Done when: `./prove check 44-01-ex2` prints "goal met: pass".
