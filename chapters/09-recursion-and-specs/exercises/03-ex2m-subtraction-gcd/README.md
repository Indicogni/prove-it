---
id: 09-03-ex2m
tier: core
minutes: 8
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The gcd by subtraction

`GcdSubFacts.lean` starts with Euclid's algorithm from lesson 09-03, complete: the decrease lemma `rem_lt`, the definition `euclid` with `termination_by b`, and `euclid_zero`, proved through the equation with `rw` and `split`. This is your model.

`gcdSub a b` computes the greatest common divisor by subtracting the smaller number from the larger until one of them is 0. Lean accepts it with the measure `a + b`. Its body has three `if`s in a row, but you will not need one `split` per `if`: `split` resolves every `if` with the same test at once, and an `if` inside a branch that a case discards goes with it. `gcdSub_zero_right` takes one or two `split`s, depending on how you close the case `¬a = 0`.

1. `gcdSub_zero_right` (GAP g1): `gcdSub a 0 = a`. Open the equation once and split. One case has the hypothesis `a = 0`: what does the goal say there?
2. `gcdSub_self` (GAP g2): `gcdSub a a = a`. This run makes one recursive call, `gcdSub (a - a) a`, so you open the equation twice. Before the second `rw [gcdSub]`, the goal must mention `gcdSub 0 a`; what turns `a - a` into `0`?

`rfl` and `decide` do not unfold `gcdSub` by default, even on numbers; go through its equation.

Repo path: `chapters/09-recursion-and-specs/exercises/03-ex2m-subtraction-gcd/GcdSubFacts.lean`

Done when: `./prove check 09-03-ex2m` prints "goal met: pass".
