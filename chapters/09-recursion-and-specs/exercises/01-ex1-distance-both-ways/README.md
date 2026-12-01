---
id: 09-01-ex1
tier: warm-up
minutes: 5
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Distance both ways

`natDist a b` is the distance between two natural numbers: the larger minus the smaller. Subtraction on `Nat` stops at `0`, so `3 - 8` is `0`; the `if` makes sure the smaller number is the one taken away.

1. Read the worked proof `natDist_zero_left`: `unfold`, one `split`, then `omega` in each case.
2. `natDist_comm` says the distance is the same both ways. After `unfold natDist`, the goal has two `if`s with different tests, `a ≤ b` and `b ≤ a`, so the proof splits twice, into four cases. The splits are written for you.
3. Put the cursor in each case and read its two hypotheses. Then fill the four GAPs, one per case. One of the four cases cannot happen: its hypotheses contradict each other. Which one?

The file is `chapters/09-recursion-and-specs/exercises/01-ex1-distance-both-ways/NatDist.lean`.

Done when: `./prove check 09-01-ex1` prints "goal met: pass".
