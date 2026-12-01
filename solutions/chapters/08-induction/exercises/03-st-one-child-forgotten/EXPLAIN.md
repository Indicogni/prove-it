<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-03-st · model answer

The teammate's `rw` list used `ihl` and never `ihr`. Every rewrite succeeded, so the error came only at the end: the goal Lean left still contains `size (mirror r)`, which only `ihr` turns into `size r`. The fix adds `ihr` to the list and finishes with `omega`, which reorders the sum. A node has two subtrees, so the `node` case has two hypotheses, and an unused one usually means a forgotten subtree.
