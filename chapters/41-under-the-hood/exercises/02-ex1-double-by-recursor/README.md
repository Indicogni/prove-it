---
id: 41-02-ex1
tier: warm-up
minutes: 5
lesson: 41-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Double by the recursor

Chapter 08 proved that `double n = 2 * n` with `induction n`. Lesson 41-02 showed that `induction` writes an application of a recursor for you. Here you write that application yourself.

1. Read the type of `Nat.rec` in the lesson (`demos/TreeRecursor.lean` prints it): a motive, a value for zero, a step from `k` to `k + 1`, and the number to take apart.
2. In GAP `g1`, replace `sorry` with one application of `Nat.rec`. Write the motive as a named argument, `(motive := fun k => …)`, with the claim for `k` after the arrow.
3. The zero case and the step are terms. Inside the step you may open a tactic block with `by`. There the goal mentions `Nat.succ k`; `show` can restate it in the form `double (k + 1)` computes to, and then the step is arithmetic.

Do not use `induction`, `cases`, `match`, `fun_induction` or `fun_cases`: each of them takes the number apart for you. The grader asks for `Nat.rec` in your proof.

File: `chapters/41-under-the-hood/exercises/02-ex1-double-by-recursor/DoubleRec.lean`

Done when: `./prove check 41-02-ex1` prints "goal met: pass".
