<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-03-ex2m · model answer

I proved that a binary tree is never deeper than it has nodes, by induction on the tree. The leaf case is a claim about two particular numbers, so `decide` settles it; `rfl` does not, because the claim is an inequality, not an equation. In the node case the hypotheses `depth l ≤ size l` and `depth r ≤ size r` are inequalities that `rw` cannot use, so the proof opens `depth` and `size` and lets `omega` combine the goal with both hypotheses from the context. Both hypotheses are needed, because either subtree may be the deeper one. The proof says nothing about balanced trees, where the depth is much smaller than the size.
