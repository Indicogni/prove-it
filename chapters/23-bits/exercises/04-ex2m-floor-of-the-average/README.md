---
id: 23-04-ex2m
tier: core
minutes: 8
lesson: 23-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The floor of the average

For natural numbers a ≤ b, the floor of the average is a plus the floor of half the gap: ⌊(a + b) / 2⌋ = a + ⌊(b − a) / 2⌋. The safe midpoint `midSafe lo hi`, that is `lo + (hi - lo) / 2`, computes the right-hand side with 64-bit words. `midSafe_toNat` says that, read as a natural number, it is the left-hand side, the floor of the average of `lo.toNat` and `hi.toNat`.

1. GAP `g1`: prove `midSafe_toNat` from a blank proof, by the `.toNat` route. One warning: `omega` does not compute `(2 : UInt64).toNat`; lesson 23-04 shows the goal where it appears. `grind` is refused in this item. `./prove hint 23-04-ex2m 2` lists the moves if you want them.
2. Delete the `-- GAP` marker. The witness below is supplied: it applies your theorem to two offsets whose true sum does not fit in 64 bits.

File: `chapters/23-bits/exercises/04-ex2m-floor-of-the-average/FloorAverage.lean`

Done when: `./prove check 23-04-ex2m` prints "goal met: pass".
