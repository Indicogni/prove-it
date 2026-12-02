---
id: 23-04-ex1
tier: warm-up
minutes: 5
lesson: 23-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The safe midpoint in range

A binary search over the byte offsets of a large log file computes its midpoint as `midSafe lo hi`, that is `lo + (hi - lo) / 2`. When `lo ≤ hi`, nothing in it wraps. `midSafe_in_range` says the midpoint lies between `lo` and `hi`. The proof takes the `.toNat` route of the lesson, and most of its lines are given: the facts about the difference and about `hi`, and the rewrites that move every comparison to `Nat`.

1. GAP `g1`: prove that the word 2, read as a natural number, is the number 2. Both sides compute to the same number.
2. Put the cursor on the `unfold midSafe` line and read the goal: `.toNat` of a sum of words, with a difference and a division inside.
3. GAP `g2`: rewrite `.toNat` of the sum, of the division and of the difference into `Nat` with the bridge lemmas of lesson 23-01, use `h2`, then finish with `omega`. `bv_decide` and `grind` are turned off for this item: the point is the number route.
4. Delete both `-- GAP` markers. The witness below is supplied: it applies your theorem to the pair of offsets near the top of the range that breaks `(lo + hi) / 2`.

File: `chapters/23-bits/exercises/04-ex1-the-safe-midpoint-in-range/MidSafeRange.lean`

Done when: `./prove check 23-04-ex1` prints "goal met: pass".
