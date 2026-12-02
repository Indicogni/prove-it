---
id: 23-05-ex3
tier: stretch
minutes: 15
lesson: 23-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# An average without overflow

`avgBits8 a b` is the bit trick of lesson 23-04 on bytes: the bits two bytes share, plus half of the bits where they differ. Lesson 23-04 claimed two things for it: it never wraps, and it needs no order between `a` and `b`. Here you prove that, read as a number, it is the floor average of `a` and `b` for every pair of bytes, in either order, under the standard axioms. Then you show that the safe midpoint `midSafe8` has no such order-free property.

1. Predict first: how many pairs does the claim cover, and on how many pairs did `decide` run out of heartbeats in lesson 23-02?
2. Region `helpers`: state the theorem yourself, named `avgBits8_toNat`: for all bytes `a` and `b`, `(avgBits8 a b).toNat` equals `(a.toNat + b.toNat) / 2`. No hypothesis about the order of `a` and `b`. The hidden checks use your theorem with exactly this statement.
3. Prove it. If you try plain `decide` first, the grader reports an error in your file, "(deterministic) timeout … maximum number of heartbeats", and says the hidden checks wait until it is fixed. Then choose a proof that reaches every pair and trusts nothing new. `bv_decide` is refused here. The kernel takes about half a minute on this claim.
4. GAP `g2`: prove `midSafe8_needs_order`. Name one pair of bytes, with `lo` above `hi`, where the safe midpoint, read as a number, is not the floor average. `#eval midSafe8 …` in your editor tells you what it computes.
5. Delete the `-- GAP` marker, then run `./prove axioms` on your file and read the list of `avgBits8_toNat`.

File: `chapters/23-bits/exercises/05-ex3-average-without-overflow/AvgBytes.lean`

Done when: `./prove check 23-05-ex3` prints "goal met: pass".
