<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves sums alone and only folds their parts: the evaluator adds them anyway, and both proofs are shorter this way.

Fails: hidden checks fold `2 + 3` and a nested sum of literals. Both theorems hold for a folder that folds nothing: they say that folding is safe, not that anything gets folded.

lesson: 40-02
