---
id: 43-03-ex3m
tier: stretch
minutes: 20
lesson: 43-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# An inequality tactic

The Math-lens Stretch of lesson 43-03, in the math package (Mathlib). Inequalities over the real numbers come in kinds that Mathlib's tactics handle: a linear consequence of the hypotheses (`linarith`), an expression built so that it is visibly positive or nonnegative (`positivity`), and a consequence that needs products of the hypotheses (`nlinarith`). Write one tactic, `ineq`, that tries each.

1. In the GAP `s1`, declare `ineq` with `syntax` (category `tactic`, no arguments), then give it one `macro_rules` rule per kind. Choose the order: the rule declared last is tried first, and when every rule fails you see the error of the rule declared first.
2. Prove `add_lt_add_of`, `sq_add_one_pos` and `lt_sq_of_one_lt` with the single line `ineq`.
3. Run the check. The course's hidden checks use `ineq` on inequalities the file does not state.

The imports are fixed: the file may import only what it imports now.

A macro you write runs while Lean reads the file, during your check too.

File: `math/chapters/43-macros/exercises/03-ex3m-an-inequality-tactic/IneqTactic.lean`

Done when: `./prove check 43-03-ex3m` prints "goal met: pass".
