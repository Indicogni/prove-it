---
id: 08-03-ex2m
tier: core
minutes: 8
lesson: 08-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Depth at most size

The depth of a tree is the number of nodes on its longest path down from the top; `max a b` is the larger of `a` and `b`. A tree is never deeper than it has nodes: `depth t ≤ size t`, where `≤` is read "at most" and typed `\le`.

1. Read `leaves_eq` in the file. It is a worked proof of lesson 08-03, complete, and it is your model.
2. Prove `depth_le_size` in the GAP: an induction on `t` with a `leaf` case and a `node` case. The leaf case is a claim about two particular numbers. In the node case the hypotheses are inequalities, which `rw` cannot use; open the definitions and let `omega` read the hypotheses from the context.

The math variant of this item; the code variant is `08-03-ex2`. Do either.

File: `chapters/08-induction/exercises/03-ex2m-depth-at-most-size/DepthSize.lean`

Done when: `./prove check 08-03-ex2m` prints "goal met: pass".
