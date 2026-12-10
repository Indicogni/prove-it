---
id: 41-03-ex2m
tier: core
minutes: 9
lesson: 41-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two definitions of even

Two definitions of the same set (math lens). A natural number is even when it leaves remainder 0 on division by 2, or when it is twice some number. On paper these define one set. In Lean they are two predicates, `fun n => n % 2 = 0` and `fun n => ∃ k, n = 2 * k`. Prove, from a blank:

1. `evens_eq`: the two predicates are equal. Equal predicates agree at every `n`, and two propositions that imply each other are equal: lesson 41-03 names the axiom behind each half.
2. `transport_even`: any statement `P` about the first set holds of the second.

The item admits only `propext` and `Quot.sound` in a footprint. `omega` handles `%`, `/` and multiplication by a numeral.

File: `chapters/41-under-the-hood/exercises/03-ex2m-two-definitions-of-even/EvenPredicates.lean`

Done when: `./prove check 41-03-ex2m` prints "goal met: pass".
