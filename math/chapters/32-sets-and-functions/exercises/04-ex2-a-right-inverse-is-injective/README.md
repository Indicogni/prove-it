---
id: 32-04-ex2
tier: core
minutes: 8
lesson: 32-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A right inverse is injective

Lesson 32-04 built a right inverse of a surjection: a function `g` with `f (g b) = b` for every `b`. Prove a little more. The `g` you build is also injective: if `g b₁ = g b₂`, then `b₁ = b₂`.

`right_inverse_injective` (GAP `g1`): the statement is locked and the proof is blank. The goal is an `∃` whose second part is an "and": a function `g`, its property, and injectivity. `Function.Injective g` reads "for any `b₁` and `b₂`, `g b₁ = g b₂` implies `b₁ = b₂`". The plan is hint 2.

Build `g` with the `choose` tactic, as the right inverse does: that is the route the grader accepts. Writing `Classical.choose` and `Classical.choose_spec` out by hand, as in the lesson's fold, is refused by the course's policy check until `Classical.choose_spec` is scheduled.

You may state helper lemmas in the `helpers` region. `aesop`, `exact?`, `apply?` and `hint` are turned off. The witness, already written, applies your theorem to halving on `ℕ`, which is surjective.

The file is `math/chapters/32-sets-and-functions/exercises/04-ex2-a-right-inverse-is-injective/RightInverseInjective.lean`.

Done when: `./prove check 32-04-ex2` prints "goal met: pass".
