---
id: 07-02-ex2
tier: core
minutes: 8
lesson: 07-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Swap and drop

Two rules of the optimiser, the peephole simplifier on chapter 02's expression trees. A rule `lhs ⇒ rhs` is sound when `lhs.eval = rhs.eval` for every subexpression. In each theorem the first line, a `show`, is supplied: it restates the goal with the arithmetic in the text, where `rw` can find it. The rewriting is yours.

1. `eval_mul_one`: the rule `e * 1 ⇒ e`. After the `show`, the goal is `e.eval * 1 = e.eval`. Which library rule has the left side `?n * 1`? Read the names in the lesson's table, and `#check` your guess.
2. `eval_add_left_comm`: the rule `a + (b + c) ⇒ b + (a + c)`. No rule from the lesson's table does it in one step (the library's `Nat.add_left_comm` does, but this item asks for the three-step regroup). Regroup the left side so that `a` and `b` sit together, swap those two (give `Nat.add_comm` its arguments, so it changes the sum you mean; the arguments are numbers as they appear after the `show` line, `a.eval`, not `a`), and regroup back. One `rw` list of three rules, or three `rw` lines.

The check asks for `rw` in both theorems. Lean prints `Expr.add a b` as `a.add b`; it is the same term.

The file is `chapters/07-equality/exercises/02-ex2-swap-and-drop/SwapAndDrop.lean`. A math variant of the same skill is `07-02-ex2m`; do either.

Done when: `./prove check 07-02-ex2` prints "goal met: pass".
