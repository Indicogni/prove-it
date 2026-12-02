---
id: 20-05-ex2m
tier: core
minutes: 8
lesson: 20-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Triangular numbers

The triangular number `triangle n` is 1 + 2 + … + n, the number of dots in a triangle with `n` rows: 1, 3, 6, 10, and so on. Here a `for` loop over `List.range n` computes it. Gauss's formula says it is n(n + 1)/2; the file states it doubled, `2 * triangle n = n * (n + 1)`, so that no division appears. Prove it in the three steps of lesson 20-05.

1. `triangle_eq_foldl`: the loop is a left fold over `List.range n`.
2. `two_mul_foldl`: twice the fold is `n * (n + 1)`. Induct on `n`. `List.range (k + 1)` is `List.range k` with `k` joined at its end, and a fold over two joined lists folds the first, then the second. Lesson 20-05 does the same for the sum of the odd numbers.
3. `two_mul_triangle`: chain the two lemmas.

The file is `chapters/20-programs-that-do-things/exercises/05-ex2m-triangular-numbers/Triangle.lean`. A code variant of the same skill is `20-05-ex2`; do either.

Done when: `./prove check 20-05-ex2m` prints "goal met: pass".
