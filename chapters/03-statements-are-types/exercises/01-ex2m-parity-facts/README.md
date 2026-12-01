---
id: 03-01-ex2m
tier: core
minutes: 8
lesson: 03-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Parity facts

Three claims about fixed values about whole numbers. The file supplies the parity check from lesson 03-01, `isEven n`, which computes `true` or `false`. Each claim is proved in one step, with `rfl` or `decide`.

1. Read each statement aloud before you write anything, and say which kind it is: an equation whose two sides compute to the same value, or another kind of claim. `≤` is read "is at most"; `%` is the remainder after division.
2. `even_hundred`: the check says 100 is even. Fill GAP g1.
3. `thirteen_sevens_le`: seven thirteens are at most a hundred. Fill GAP g2.
4. `ninety_one_not_mult_three`: the claim "91 is a multiple of 3" is false. You cannot prove a false claim, so the statement is its **Bool form**: `decide` runs the claim's decision procedure, and the statement says the answer is `false`. Fill GAP g3.

This is the math variant. The code variant, 03-01-ex2, practises the same skill on HTTP status codes; do either.

Repo path: `chapters/03-statements-are-types/exercises/01-ex2m-parity-facts/ParityFacts.lean`

Done when: `./prove check 03-01-ex2m` prints "goal met: pass".
