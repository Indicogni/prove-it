---
id: 02-02-ex2m
tier: core
minutes: 8
lesson: 02-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Every bracket for four players

A knockout tournament can be drawn as a binary tree: each leaf is a player, and each node is a match between the winners of its two subtrees. The file supplies `BinTree` from lesson 02-02 and lists the brackets for three players as `threeLeafTrees`: either the first two players meet and the winner plays the third, or the last two meet first. You list every bracket for four players. You write a list of values, not a proof.

1. Count first, on paper. The final splits the players into a left group and a right group, and each group needs at least one player. For each way to split four players, how many brackets does each side have?
2. In GAP g1, replace `sorry` with a list `[t1, t2, …]` of every binary tree with exactly four leaves, each written with `BinTree.node` and `BinTree.leaf`. Each tree appears once; the order does not matter.
3. Delete the `-- GAP` marker at the end of the line you replace. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

The hidden checks evaluate three things: every tree in your list has four leaves; no tree appears twice; and your list has as many trees as there are binary trees with four leaves, so none is missing.

Repo path: `chapters/02-data-you-define/exercises/02-ex2m-five-brackets/FiveBrackets.lean`

Done when: `./prove check 02-02-ex2m` prints "goal met: pass".
