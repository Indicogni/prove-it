---
id: 36-02-ex2
tier: core
minutes: 8
lesson: 36-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Commuting rotations

Mathlib proves, once for every group, that the inverse of a product reverses the order: `mul_inv_rev a b : (a * b)⁻¹ = b⁻¹ * a⁻¹`. For the four rotations of a square the order does not matter, so the inverse of a product is also the product of the inverses in the same order. That is false in groups that do not commute, so no lemma about every group proves it. You supply the missing fact.

The file is `math/chapters/36-structures-and-blueprints/exercises/02-ex2-commuting-rotations/CommutingRotations.lean`. It supplies `Rot`, its laws and its Mathlib `Group` instance, then the locked theorem `rot_inv_mul_distrib (a b : Rot) : (a * b)⁻¹ = a⁻¹ * b⁻¹`.

1. In the `helpers` region, state and prove a lemma named `rot_mul_comm`: any two rotations `a` and `b` commute, `a * b` equals `b * a`. Write the statement yourself.
2. Prove `rot_inv_mul_distrib` (GAP `g1`) with Mathlib's `mul_inv_rev` and your `rot_mul_comm`. The grader checks that your proof names both, and that it does not check the rotations one by one: `cases`, `induction`, `rcases`, `obtain`, `fin_cases`, `match`, `grind`, `decide` and `rfl` are refused there, and so are the terms `rfl` and `Eq.refl`.

A hidden check applies your `rot_mul_comm` to two rotations of its own, so its statement must say that any two rotations commute. The `#check` card of `mul_inv_rev` is in `math/chapters/36-structures-and-blueprints/demos/InstanceCards.lean`. The point is to combine a theorem about every group with one fact about this group.

Done when: `./prove check 36-02-ex2` prints "goal met: pass".
