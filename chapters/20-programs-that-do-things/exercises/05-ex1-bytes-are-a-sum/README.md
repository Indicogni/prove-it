---
id: 20-05-ex1
tier: warm-up
minutes: 5
lesson: 20-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Bytes are a sum

`sumArr` is the chapter's first loop: it adds up the response sizes, in bytes, in a server's log. Prove that it computes the sum of the sizes, `a.toList.sum`, in the three steps of lesson 20-05. Step 1 is done for you: `sumArr_fold` says the loop is a left fold of `+` from 0.

1. `fold_add`: the fold, started from any total `acc`, ends at `acc` plus the list's sum. Prove it by induction on the list, with `acc` generalized. The step case needs its hypothesis for a different starting total than the one in the goal.
2. `sumArr_eq_sum`: chain `sumArr_fold` and `fold_add` with `rw`, then close the arithmetic that is left.

The file is `chapters/20-programs-that-do-things/exercises/05-ex1-bytes-are-a-sum/SumBytes.lean`. The grader asks for `induction` in `fold_add`: a library lemma found by search would skip the step this item practises.

Done when: `./prove check 20-05-ex1` prints "goal met: pass".
