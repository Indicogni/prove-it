---
id: 02-03-ex2m
tier: core
minutes: 8
lesson: 02-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the matches

A knockout tournament is a binary tree: each leaf is a player, and each node is a match between the winners of its two subtrees. The file supplies `BinTree` from lesson 02-02 and three brackets, `final`, `semis` and `bye`. You write two counts, by recursion on the tree.

1. GAP g1 is the body of `BinTree.leaves`, the number of players. Start it with `match t with`. A tree is either `BinTree.leaf` or `BinTree.node l r`, with two subtrees `l` and `r`; write one row for each. How many players is one leaf? How many players does a node have, given the players of `l` and of `r`?
2. GAP g2 is the body of `BinTree.nodes`, the number of matches, with the same two rows. How many matches does one leaf hold? A node is one match, plus the matches below it. Count the matches on their own, by recursion on the tree, and do not read them off `leaves`: `leaves` minus one would assume the pattern instead of counting. The item refuses `-`, which blocks the plainest way to write that shortcut. It cannot block every way (a `match` on `t.leaves` can drop one without `-`), and the hidden checks evaluate the counts only, so they cannot tell such a shortcut from a count; the point of the item is the recursion.
3. In a row for `BinTree.node l r`, the recursive call on the left subtree is written `l.leaves` (or `BinTree.leaves l`; the two mean the same).
4. Delete both `-- GAP` markers when you replace the `sorry` lines, and run the check.

Before you run it, count by hand on the three supplied brackets. Do you see a pattern between players and matches?

The hidden checks evaluate both functions on three brackets you have not seen (one leaf on its own, six players, eight players), compare each result with the right count, and check that each of those brackets has one more player than it has matches.

Repo path: `chapters/02-data-you-define/exercises/03-ex2m-count-the-matches/TournamentCount.lean`

This is the math variant. The code variant, 02-03-ex2, practises the same skill on a list of session phases; do either.

Done when: `./prove check 02-03-ex2m` prints "goal met: pass".
