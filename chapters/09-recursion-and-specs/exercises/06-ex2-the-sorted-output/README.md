---
id: 09-06-ex2
tier: core
minutes: 8
lesson: 09-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The sorted output

The file holds the pure part of `sortlines` and its theorem `sortNumbers_sorted`, proved: what the program prints is sorted, whatever the input lines are. Two changed programs reuse its parts.

1. `sortUpTo_sorted`: `sortUpTo limit` keeps only the numbers up to `limit`, then sorts. Prove its output is sorted. Follow the model: only the list handed to the sort has changed.
2. `addReading_sorted`: `addReading x` puts one more number `x` into the sorted output with `insert`. Prove its output is sorted. Two theorems already in the file meet here.

Neither proof needs to look inside the parsing. Ask yourself why, and what that says about what the theorems cover. The `#guard` lines test the parsing on a few inputs; the shell `main` at the end is supplied and is not part of any theorem.

The file is `chapters/09-recursion-and-specs/exercises/06-ex2-the-sorted-output/SortedOutput.lean`. The math variant of this item is `09-06-ex2m`; do either.

Done when: `./prove check 09-06-ex2` prints "goal met: pass".
