<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-03-ex2 · model answer

I proved that mirroring a tree keeps its depth, for every tree, by changing the worked `size_mirror`: the same induction and the same order of moves, with `depth` opened twice instead of `size`. After the rewrites the goal says `max (depth r) (depth l) + 1 = max (depth l) (depth r) + 1`, and `omega`, which knows how `max` behaves, closes it. If `depth` is opened only once, the right side keeps `depth (Tree.node v l r)`, which `omega` treats as an unknown number, and it fails. The theorem depends on `mirror` swapping the subtrees and leaving the value alone; it says nothing about the depth of a real UI tree or folder tree.
