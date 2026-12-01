<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-03-ex1 · model answer

I proved that mirroring a tree twice gives back the same tree, for every tree. The node case opens `mirror` twice, once for each mirror, which leaves `Tree.node v (mirror (mirror l)) (mirror (mirror r))`; then `ihl` and `ihr`, the claim for each subtree, turn it into `Tree.node v l r`, and `rw` closes the goal because both sides are the same. Leaving out `ihr` leaves `mirror (mirror r)` in the goal, and opening `mirror` only once leaves no `mirror (mirror l)` for `ihl` to rewrite. The proof says nothing about a real layout or a UI toolkit; it is about this file's `Tree` and `mirror`.
