---
id: 09-05-ex2m
tier: core
minutes: 8
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which map keeps order

The file supplies `double_sorted`, proved: multiplying every element of a sorted list by `2` gives a sorted list, by rule induction on the proof that the input is sorted. It is your model for one of two statements, not for both.

`shift c` takes `c` from every element, and `flip c` takes every element from `c`; on natural numbers `-` stops at `0`.

1. `shift_sorted` (GAP g1): for every `c`, `shift c` sends a sorted list to a sorted list. Which hypothesis gives `x - c ≤ y - c` in the case `cons`?
2. `flip_unsorted` (GAP g2): `flip 10` does not send every sorted list to a sorted list. Try `flip 10` on a few sorted lists by hand first. Why can rule induction not prove this statement, and what does a "not every" claim need instead?

The file ends with a witness: `shift_sorted` at `c = 5`, applied to a proof of `Sorted [1, 7]` built by the rules.

The file is `chapters/09-recursion-and-specs/exercises/05-ex2m-which-map-keeps-order/MapOrder.lean`. A code variant of the same skill is `09-05-ex2`; do either.

Done when: `./prove check 09-05-ex2m` prints "goal met: pass".
