---
id: 08-02-ex1
tier: warm-up
minutes: 5
lesson: 08-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Mirroring keeps the sum

A binary tree holds a number at every node. `mirror` swaps the two subtrees of every node, all the way down, and `total` adds up the numbers. Mirroring moves the numbers around, so it should not change their sum.

1. Read the statement `total_mirror` in the file. The induction on `t` is supplied, and so is the `leaf` case.
2. Fill the `node` case, GAP `g1`. The context there has the value `v`, the subtrees `l` and `r`, and one hypothesis per subtree: `ihl` about `l` and `ihr` about `r`. Open the definitions until the goal mentions what the hypotheses mention, use both hypotheses, and finish the arithmetic.
3. Delete the `-- GAP` marker.

The file is `chapters/08-induction/exercises/02-ex1-mirror-keeps-the-sum/MirrorSum.lean`.

Done when: `./prove check 08-02-ex1` prints "goal met: pass".
