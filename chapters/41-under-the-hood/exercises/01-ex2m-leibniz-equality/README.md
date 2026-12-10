---
id: 41-01-ex2m
tier: core
minutes: 8
lesson: 41-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Leibniz equality

Leibniz's principle of the identity of indiscernibles, read in one direction: `a` and `b` are equal when every property of `a` is also a property of `b`. In Lean, a property of numbers is a predicate `P : Nat → Prop`, and the definition quantifies over all of them:

`def LeibnizEq (a b : Nat) : Prop := ∀ P : Nat → Prop, P a → P b`

The file pins what `#check LeibnizEq` prints: `LeibnizEq a b` is a proposition, although it ranges over every predicate on numbers, and so over propositions built from `LeibnizEq` itself. That is the impredicativity of lesson 41-01 at work.

1. Prove `leibniz_iff`: Leibniz equality and `=` say the same thing about two numbers. For the direction from `LeibnizEq a b` to `a = b`, you choose the property `P`: which property of `a` is, at `b`, the equation you want?
2. Prove `leibniz_symm`: from `LeibnizEq a b`, conclude `LeibnizEq b a`, without citing `leibniz_iff` (the grader refuses a proof that does). Any honest route counts, including one that first gets `a = b` from `h` the way step 1 did. Hint 2 holds a challenge for a second attempt: a proof that never mentions `=`.

A witness, `leibniz_symm_witness`, is supplied: it applies `leibniz_symm` to 3 and 3, so the hypothesis can hold. The grader also holds both theorems to the constructive axioms, `propext` and `Quot.sound` at most.

File: `chapters/41-under-the-hood/exercises/01-ex2m-leibniz-equality/Leibniz.lean`

Done when: `./prove check 41-01-ex2m` prints "goal met: pass".
