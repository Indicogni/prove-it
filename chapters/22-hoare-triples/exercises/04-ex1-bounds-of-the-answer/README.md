---
id: 22-04-ex1
tier: warm-up
minutes: 5
lesson: 22-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Bounds of the answer

`bsearchMid` is the lesson's binary search with the textbook midpoint, `mid := (lo + hi) / 2`. Its soundness theorem, `bsearchMid_sound`, says more than "the cell holds the target": the answer's index also lies between `lo` and `hi - 1`, the window the call was asked to search. The proof follows the search with `fun_induction`, one case per branch. Every case but `case1` is written for you.

1. Put the cursor in GAP `g1`, in `case1`, and read the state: `hFound` says the search returned the middle cell, and the goal is a conjunction of three facts.
2. Prove `case1`: match `hFound` to learn what `idx` is, split the conjunction, turn the Boolean test `hEq` into the equation, and prove the two bounds. Read each bound's goal before you call `omega`: it is about the answer's index as the search returned it, `mid` packed together with its range proof `hMid` (a `Fin`), and `omega` does not unpack that. `show lo ≤ mid` restates the goal about the plain number `mid`; after it, `omega` uses the value of `mid` and closes the goal.
3. Delete the `-- GAP` marker. The witness `bsearchMid_sound_witness` below is supplied: it runs the search for 8 in `stamps` and applies your theorem to the answer. The witness is not about its conclusion, which `decide` could check alone: its point is that the theorem's hypotheses, the precondition and the run, hold for one real input, so the theorem is not true only because they never hold.

File: `chapters/22-hoare-triples/exercises/04-ex1-bounds-of-the-answer/BsearchBounds.lean`

Done when: `./prove check 22-04-ex1` prints "goal met: pass".
