<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-02-ex1 · model answer

I proved that mirroring a tree keeps the sum of its values, for this file's `Tree`, `mirror` and `total`. The proof takes the tree apart the way `mirror` does: the `leaf` case computes at once, and in the `node` case `rw [mirror]` swaps the subtrees one level down, the two `rw [total]` open the sum on each side, and `ihl` and `ihr` replace `total (mirror l)` and `total (mirror r)`. What is left is the same three numbers added in another order, which `omega` closes. Without the two hypotheses the step could not close, because `total (mirror l)` does not compute when `l` is unknown. The proof says nothing about a tree type other than this one, or about a `mirror` that also changed the values.
