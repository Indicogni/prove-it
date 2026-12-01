---
id: 10-04-ex2m
tier: core
minutes: 8
lesson: 10-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three closers, four facts

`three_facts` proves three facts of three different shapes: a divisibility claim between two numerals, a claim about the remainder of a variable, and a gcd identity. Its proof splits the statement into three goals and closes each with its own closer. Your statement, `four_facts`, adds a fourth fact and changes the gcd.

1. Read `three_facts`. For each goal, say why its closer fits: is the goal closed (no variables), linear arithmetic, or an identity a `simp` lemma states?
2. In the GAP of `four_facts`, split the statement into four goals with `refine`, then close all four with one line: `all_goals first | …`, listing the closers you need.
3. Swap the order of your alternatives, or drop one, and read the error. Whose failure does Lean show?

`try?` is turned off in this check. `Nat.gcd 0 a` is the gcd of 0 and `a`; Lean prints `Nat.gcd a 0` as `a.gcd 0`.

Repo path: `chapters/10-automation/exercises/04-ex2m-three-closers/ThreeClosers.lean`

Done when: `./prove check 10-04-ex2m` prints "goal met: pass".
