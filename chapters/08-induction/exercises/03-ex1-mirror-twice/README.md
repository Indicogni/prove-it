---
id: 08-03-ex1
tier: warm-up
minutes: 5
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Mirror twice

Mirroring a tree twice gives back the tree you started with: `mirror (mirror t) = t`. The induction on `t` and the `leaf` case are supplied.

1. Put the cursor on the `| node v l r ihl ihr =>` line and read the goal and the two hypotheses `ihl` and `ihr`.
2. In the GAP, open `mirror` as often as the goal needs, then rewrite with both hypotheses. When both sides are the same tree, `rw` closes the goal itself.

File: `chapters/08-induction/exercises/03-ex1-mirror-twice/MirrorTwice.lean`

Done when: `./prove check 08-03-ex1` prints "goal met: pass".
