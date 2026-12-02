---
id: 36-05-ex1
tier: warm-up
minutes: 6
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Squares to one

A paper result in two sentences. Let `G` be a group in which every element squares to `1`, that is, `g * g = 1` for every `g`.

1. Every element is its own inverse: `g * g = 1` says that `g` undoes `g`.
2. So any two elements commute: `a * b` is its own inverse, the inverse of `a * b` is `b⁻¹ * a⁻¹`, and by sentence 1 that is `b * a`.

The blueprint has two nodes and one edge: `comm_of_sq` uses `inv_self`. Both statements are written and locked. `g⁻¹` is read "g inverse".

1. `inv_self` (GAP `g1`): prove it. Mathlib has a fact that turns `a * b = 1` into `a⁻¹ = b`; lesson 36-05's IN YOUR EDITOR says how to find one. You do not need to write `⁻¹` yourself.
2. `comm_of_sq` (GAP `g2`): prove it with a chain of rewrites, following sentence 2. Its proof must cite `inv_self` by name: that is the edge of the blueprint. Start by rewriting `a * b` backwards with `inv_self h (a * b)`, so that the goal shows the inverse of `a * b`. Mathlib's `mul_inv_rev` turns the inverse of a product into a product of inverses.
3. Run the check. If `inv_self` is still `sorry`, read what the check says about `comm_of_sq`.

The two witnesses at the end of the file apply each theorem to the remainders modulo 2 written as a group with `*`, so the hypothesis "every element squares to `1`" can hold. They are written for you.

The file is `math/chapters/36-structures-and-blueprints/exercises/05-ex1-squares-to-one/SquaresToOne.lean`.

Done when: `./prove check 36-05-ex1` prints "goal met: pass".
