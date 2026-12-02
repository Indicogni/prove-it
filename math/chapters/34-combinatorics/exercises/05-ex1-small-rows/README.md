---
id: 34-05-ex1
tier: warm-up
minutes: 5
lesson: 34-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Small rows

Row 3 of Pascal's triangle reads the same from both ends. `row_three_symm` states it entry by entry: for `k` in `Finset.range 4`, `(3 : ℕ).choose k = (3 : ℕ).choose (3 - k)`. Each single case is a closed computation, but `k` is a variable, so `decide` on its own has nothing to evaluate.

1. Split the hypothesis `hk` with `fin_cases`, so that each value of `k` gets its own goal. Put the cursor after that line and count the goals.
2. Each goal is now closed: no variable is left in it. Close all of them with one line, using `all_goals` and the decider from chapter 10.
3. Delete the `-- GAP` marker.

The proof must use `fin_cases`, and `interval_cases` is turned off here: the exercise is the split by membership. The witness `row_three_symm_witness`, which uses your theorem at `k = 1`, is supplied.

File: `math/chapters/34-combinatorics/exercises/05-ex1-small-rows/SmallRows.lean`

Done when: `./prove check 34-05-ex1` prints "goal met: pass".
