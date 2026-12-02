---
id: 09-06-ex2
tier: core
minutes: 10
lesson: 09-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The sorted output

The file holds the pure part of `sortlines` and its theorem `sortNumbers_sorted`, proved: what the program prints is sorted, whatever the input lines are. Two changed programs reuse its parts.

1. `addReading_sorted`: `addReading x` puts one more number `x` into the sorted output with `insert`. Prove its output is sorted. Two theorems already in the file meet here.
2. `addChecked_ok`: `addChecked limit x` checks the reading first, with `Except` and `do` as in lesson 02-06: a reading above `limit` stops the run with an error, and any other reading goes to `addReading`. Prove that a success promises two things: the reading was within the limit, and the output is sorted. The model is `checkRange_ok` in lesson 09-06 ("A check you can prove something about"): unfold the definitions in the hypothesis `h`, take the `if` apart with `split at h`, and settle each case with `cases h`. Your first theorem finishes the sorted half.

The witness `addChecked_ok_witness` is supplied: it puts the reading 10, under the limit 100, through your theorem, so its hypothesis can hold.

Neither proof needs to look inside the parsing. Ask yourself why, and what that says about what the theorems cover. The `#guard` lines test the programs on a few inputs; the shell `main` at the end is supplied and is not part of any theorem.

The file is `chapters/09-recursion-and-specs/exercises/06-ex2-the-sorted-output/SortedOutput.lean`. The math variant of this item is `09-06-ex2m`; do either.

Done when: `./prove check 09-06-ex2` prints "goal met: pass".
