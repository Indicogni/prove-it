---
id: 07-gate
tier: gate
minutes: 20
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 07: an optimiser's rewrite rules are sound

## Requirement

A peephole optimiser simplifies chapter 02's expression trees with rewrite rules. A rule
`lhs ⇒ rhs` is sound when it keeps the value: `lhs.eval = rhs.eval` for every choice of the
subexpressions in it. Prove five rules sound.

**Part A: rewrite only, no `omega`.** Three rules need library equations about `*` and `+` (lesson
07-02), used with `rw`. The third, `eval_factor`, merges two neighbouring terms of a sum that share a
right factor; it is planned as one rewrite list with two rules, and you choose which rules, in
which order and in which direction. **Part B: `omega` allowed.**
Two rules end in linear arithmetic, where `omega` may finish (lesson 07-05).

Each proof starts with a supplied `show` line, which restates the goal about natural numbers;
Lean accepts it because the two forms are equal by computation (lesson 07-01). The statements,
the `show` lines and the two-link `calc` of `eval_shift` are supplied; the reasons are yours.

`ANSWERS.toml` asks you to predict the goal after one rewrite, before you run anything. Write it
as Lean prints it.

## Required interface

| File | Name | Statement | Yours |
|---|---|---|---|
| `OptimiserRules.lean` | `Expr`, `Expr.eval` | the expression tree and its value, as in chapter 02 | nothing |
| | `eval_mul_comm` (A1) | `(Expr.mul a b).eval = (Expr.mul b a).eval` | g1, with `rw` |
| | `eval_distrib` (A2) | `(Expr.mul a (Expr.add b c)).eval = (Expr.add (Expr.mul a b) (Expr.mul a c)).eval` | g2, with `rw` |
| | `eval_factor` (A3) | `(Expr.add (Expr.mul a c) (Expr.add (Expr.mul b c) d)).eval = (Expr.add (Expr.mul (Expr.add a b) c) d).eval` | g3, with `rw` |
| | `eval_double` (B1) | `(Expr.add e e).eval = (Expr.mul (Expr.num 2) e).eval` | g4 |
| | `eval_shift` (B2) | `(Expr.mul (Expr.add a (Expr.num 1)) b).eval = (Expr.add (Expr.mul a b) b).eval` | g5, g6 (one reason per link) |
| `ANSWERS.toml` | `after_rw` | the goal after one rewrite | the answer |

## What the grader checks

`./prove check --gate 07` checks that the five statements, `Expr` and `Expr.eval` are exactly as
given; that no `sorry` is left and the axioms are within the standard list; that your lines use
only what the course has introduced by lesson 07-05 on every path (so no `rw … at`, `rwa`,
`funext` or `simp`), with `rw` in each part A proof and no `omega` there; that each rule holds on
concrete expressions such as `3 * (4 + 5)`; and that your predicted goal matches Lean's. In one
line: the statement lock, the axioms and the kernel's check are hard to fake on your machine; the
tactic rules are not, because you own the files.

The paper item is `PAPER.md`; its rubric is "07-gate paper rubric" in
`chapters/07-equality/HINTS.md`. If the gate fails, read which check and which theorem the report
names. A wrong answer names the question and a lesson to revisit, never the answer. Retake on the twin (`./prove check --gate 07 --twin`) after at least a day.
On the math lens you may take the twin first; the primary is then your retake.

Done when: `./prove check --gate 07` prints "goal met: pass".
