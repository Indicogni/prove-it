---
id: 09-02-ex2
tier: core
minutes: 8
lesson: 09-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The sort that keeps one

The file supplies two worked theorems about `badSort`, which returns `[]`: every output is sorted (`badSort_sorted`, one use of `Sorted.nil`), and the output on `[5]` is not a permutation of `[5]` (`badSort_not_perm`). The changed function is `headSort`: it returns `[]` for `[]`, and the first element alone for any other list.

1. `headSort_sorted`: every output of `headSort` is sorted. The model's one-line proof does not work here, because the output is not always `[]`. Split on the shape of `xs` with `cases xs`, then name each case with `next =>` and `next x rest =>`. In each case, read the goal: which rule concludes it?
2. `headSort_not_perm`: on `[2, 1]` the output is not a permutation of the input. Both lists are written out in full; the model shows how such a statement is checked.

Then answer for yourself: which half of `IsSortOf` does `headSort` meet, and which does it miss?

The file is `chapters/09-recursion-and-specs/exercises/02-ex2-the-sort-that-keeps-one/HeadSort.lean`. A math variant of the same skill is `09-02-ex2m`; do either.

Done when: `./prove check 09-02-ex2` prints "goal met: pass".
