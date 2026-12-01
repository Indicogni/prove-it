---
id: 08-03-ex2
tier: core
minutes: 8
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Depth of a mirror

The depth of a tree is the number of nodes on its longest path down from the top; `max a b` is the larger of `a` and `b`. Mirroring keeps the depth: `depth (mirror t) = depth t`.

1. Read `size_mirror` in the file. It is the worked proof of lesson 08-03, complete, and it is your model.
2. Prove `depth_mirror` in the GAP: an induction on `t` with a `leaf` case and a `node` case. Change the model where the statement changed: which definition do you open now, and how often?
3. Run the check. If `omega` fails, read the terms it lists: a term that still contains `Tree.node` means a definition was not opened.

The code variant of this item; the math variant is `08-03-ex2m`. Do either.

File: `chapters/08-induction/exercises/03-ex2-depth-of-a-mirror/DepthMirror.lean`

Done when: `./prove check 08-03-ex2` prints "goal met: pass".
