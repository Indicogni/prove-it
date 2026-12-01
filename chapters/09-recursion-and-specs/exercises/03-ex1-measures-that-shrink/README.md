---
id: 09-03-ex1
tier: warm-up
minutes: 5
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Measures that shrink

`Shrinking.lean` holds two loops written as recursion. `rounds lo hi` counts the rounds of a binary search on the interval from `lo` to `hi`; its measure is the width `hi - lo`. `remSub a b` computes a remainder by taking `b` away until less than `b` is left; its measure is `a`. Each definition is complete, and each one's `decreasing_by` applies a lemma. Those two lemmas are your gaps.

1. `width_shrinks` (GAP g1): when the interval is more than one wide, moving `lo` up to the midpoint makes the width smaller. Compare its statement with the `if` in `rounds`: where does the hypothesis `h` come from?
2. `sub_shrinks` (GAP g2): when `b` is not 0 and `a` is not below `b`, taking `b` away makes `a` smaller. Which two branches of `remSub` give the two hypotheses?

Until both lemmas are proved, Lean reports `sorry` for the definitions too: their termination proofs use the lemmas.

Repo path: `chapters/09-recursion-and-specs/exercises/03-ex1-measures-that-shrink/Shrinking.lean`

Done when: `./prove check 09-03-ex1` prints "goal met: pass".
