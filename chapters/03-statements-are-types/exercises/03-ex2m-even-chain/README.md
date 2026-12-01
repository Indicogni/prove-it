---
id: 03-03-ex2m
tier: core
minutes: 8
lesson: 03-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The even chain

A chain of parity facts: 28 is even, so 30 is, so 32 is. `IsEven n` states that `n` is even, and `even_add_two` says that adding 2 to an even number gives an even number. The helper `even_thirty` is a hole, and the supplied theorem `even_thirty_two` is built on it.

1. Before you change anything, run `./prove axioms chapters/03-statements-are-types/exercises/03-ex2m-even-chain/EvenChain.lean`. Find the line for `even_thirty_two`. Its proof has no `sorry` of its own. Note what the line says.
2. Fill g1: prove `even_thirty`, one step up from `even_twenty_eight`. Use `_` for the number.
3. Fill g2: prove `even_pair_32_34`, a pair. Its left half is `even_thirty_two`; its right half is one more step up from it.
4. Run `./prove axioms` on the file again, and compare the line for `even_thirty_two` with step 1.

`trivial` is turned off for this item, because it closes every claim here without the `_` holes and named pieces the item teaches. The file also has the line `attribute [irreducible] IsEven` after `even_twenty_eight`: from there on Lean may not unfold `IsEven`, so only the steps of `even_add_two` prove the claims (lesson 03-03, the fold on numerals).

The file is `chapters/03-statements-are-types/exercises/03-ex2m-even-chain/EvenChain.lean`. A code variant of the same skill is `03-03-ex2`; do either.

Done when: `./prove check 03-03-ex2m` prints "goal met: pass".
