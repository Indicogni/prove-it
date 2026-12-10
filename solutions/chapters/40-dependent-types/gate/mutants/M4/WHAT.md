<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Folds a sum only when both sides are literals as written, without folding them first: one pass, no recursion, and the configs we ship are flat.

Fails: hidden checks fold `(1 + 2) + 3`, which should become one literal, and a sum whose right side is itself a sum of literals.

lesson: 40-02
