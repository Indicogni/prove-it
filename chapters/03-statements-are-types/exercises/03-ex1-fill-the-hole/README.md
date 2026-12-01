---
id: 03-03-ex1
tier: warm-up
minutes: 5
lesson: 03-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Fill the hole

`IsEven n` states that `n` is even, and `even_add_two` says that adding 2 to an even number gives an even number. The first theorem, `even_twelve_from`, is worked for you: `even_add_two _ h` proves that 12 is even from a proof `h` that 10 is even, and `_` lets Lean work out the number 10.

1. Before you change anything, run `./prove axioms chapters/03-statements-are-types/exercises/03-ex1-fill-the-hole/FillTheHole.lean`. Find the line for `even_eight`. Its proof has no `sorry`, yet it is built on `even_six`, which has one. Note what the line says.
2. Fill g1: prove `even_six` from `even_four`, in the shape of the worked proof.
3. Fill g2: prove `even_sixteen_from` from `h`, in the same shape.
4. Run `./prove axioms` on the file again, and compare the line for `even_eight` with step 1.

`trivial` is turned off for this item, because it would close the goals without the `_` hole the item teaches. The file also has the line `attribute [irreducible] IsEven` after `even_four`: from there on Lean may not unfold `IsEven`, so a proof of `IsEven 4` no longer passes for a proof of `IsEven 6`, and only the steps of `even_add_two` prove the claims (lesson 03-03, the fold on numerals).

The file is `chapters/03-statements-are-types/exercises/03-ex1-fill-the-hole/FillTheHole.lean`.

Done when: `./prove check 03-03-ex1` prints "goal met: pass".
