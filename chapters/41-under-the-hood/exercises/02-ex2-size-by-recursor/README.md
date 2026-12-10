---
id: 41-02-ex2
tier: core
minutes: 10
lesson: 41-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Size by the recursor

`size` counts the leaves and nodes of a tree by pattern matching, and lesson 41-02 showed what Lean turned it into. Here you skip the pattern matching and write the count straight into the recursor.

1. In GAP `s1`, write the body of `sizeR` as one application of `Tree.rec`: a value for `leaf`, a function for `node`, and the tree `t`. The function for `node` receives four arguments: the two subtrees, then the recursor's results for them. Do not use `match`, `size` or `sizeR` in the body; the grader refuses them.
2. Prove `sizeR_three`: the kernel computes `sizeR` on a node with two leaves.
3. In the `helpers` region at the end of the file, state and prove a theorem named `sizeR_eq`, with one explicit argument `t`: the two definitions agree on every tree. A hidden check reads your statement and accepts it only if it says that.

The header says `noncomputable`, so Lean makes no program from `sizeR`. Keep it: the lesson's error shows what happens without it.

File: `chapters/41-under-the-hood/exercises/02-ex2-size-by-recursor/SizeRec.lean`

Done when: `./prove check 41-02-ex2` prints "goal met: pass".
