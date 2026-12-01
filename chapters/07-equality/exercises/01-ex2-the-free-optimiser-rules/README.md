---
id: 07-01-ex2
tier: core
minutes: 8
lesson: 07-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The free optimiser rules

A peephole optimiser simplifies an expression tree by rewrite rules such as `e * 0 ⇒ 0`. A rule is sound when the expression before it and the expression after it evaluate to the same number, for every subexpression `e`. This file uses chapter 02's `Expr` and `Expr.eval`. Lean prints `Expr.eval e` as `e.eval` and `Expr.add a b` as `a.add b`; each is the same term.

1. `eval_mul_zero`, the rule `e * 0 ⇒ 0`: compute the left side in your head, one line of `eval` and one line of `*`, then let Lean check it.
2. `eval_fold_add`, constant folding: the sum of two number leaves becomes one leaf holding the sum. Both sides compute to `a + b`.
3. `eval_zero_add_of`, the rule `0 + e ⇒ e`. The left side computes to `0 + e.eval` and stops there, so no computation finishes the proof. The supplied `change` line shows that state. The fact the proof needs is handed in as the hypothesis `hz : ∀ n : Nat, 0 + n = n`. Use it at the right number. Below it, `eval_zero_add_of_witness` is the check that the hypothesis can hold: it applies the theorem to the library's proof of that fact, which lesson 07-02 introduces. A `_witness` theorem shows as `sorry` in the starter report until the theorem it uses is proved.

File: `chapters/07-equality/exercises/01-ex2-the-free-optimiser-rules/FreeOptimiserRules.lean`

Done when: `./prove check 07-01-ex2` prints "goal met: pass".
