---
id: 04-03-st
tier: read-state
minutes: 6
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The sum that splits wrong

The statement `3 ∣ 1 + 2` is true: 1 + 2 is 3, and 3 divides 3. A teammate tried to prove it by working backward with the sum rule `Nat.dvd_add`, and got stuck.

Read the teammate's attempt, `chapters/04-the-proof-state/demos/SumSplitThree.lean`. Step through it in the editor (put the cursor at the end of each tactic line), or print every step with:

```sh
./prove goals chapters/04-the-proof-state/demos/SumSplitThree.lean
```

Add `:<line of the apply Nat.dvd_add line>` to the file name to print the state before and after that one line.

1. In `chapters/04-the-proof-state/NOTES.md` (written by `./prove notes 04`), under 04-03, write the step after which the goal became unprovable, and why. Check your note against "04-03-st hint 3" in `HINTS.md`; the grader checks only the proofs.
2. Prove the same statement, `three_dvd_sum`, in the starter, without splitting the sum: fill GAP g1.
3. `dvd_double` says that a divides a + a. Here splitting the sum is the right move: fill GAP g2, starting with the teammate's `apply` line, and close each goal it leaves in its own bullet.

Repo path: `chapters/04-the-proof-state/exercises/03-st-the-sum-that-splits-wrong/SumSplit.lean`

Done when: `./prove check 04-03-st` prints "goal met: pass".
