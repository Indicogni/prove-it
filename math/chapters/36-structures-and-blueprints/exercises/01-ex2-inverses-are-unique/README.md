---
id: 36-01-ex2
tier: core
minutes: 10
lesson: 36-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Inverses are unique

The laws of `MyGroup` say that `a⁻¹` undoes `a` from the left. This exercise shows that nothing else can undo `a` from the right, and uses that to prove `a⁻¹⁻¹ = a`: the inverse of `a⁻¹` is `a`.

1. In the `helpers` region, state and prove a lemma named `inv_unique`: for every `MyGroup` and all elements `a` and `b`, if `a * b = 1`, then `b = a⁻¹`. The statement is yours to write; give it the same `{G : Type} [MyGroup G]` arguments as the locked theorem. On paper: `b = 1 * b = (a⁻¹ * a) * b = …`, and finish with the hypothesis.
2. `inv_inv` (GAP `g1`): the statement is locked. Prove it with `inv_unique`. Read your lemma with `a⁻¹` in the place of `a`: which law gives its hypothesis, and which way round is the equation it returns?

The grader checks that your proof of `inv_inv` uses `inv_unique`, and a hidden check applies your `inv_unique` to two elements of its own: from `a * b = 1` it must give `b = a⁻¹`. A lemma left with `sorry` shows up in the axioms of `inv_inv`, and the item fails.

The file is `math/chapters/36-structures-and-blueprints/exercises/01-ex2-inverses-are-unique/InversesAreUnique.lean`.

Known course bug: the grader does not yet accept `⁻¹` in the lines you write. Until it is fixed, `./prove check 36-01-ex2` cannot print the line below: treat the exercise as done when the only failures it prints are `policy:` lines about `⁻¹`.

Done when: `./prove check 36-01-ex2` prints "goal met: pass".
