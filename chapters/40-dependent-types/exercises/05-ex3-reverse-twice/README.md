---
id: 40-05-ex3
tier: stretch
minutes: 15
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Reverse twice

A display shows a batch of readings newest first, so the batch is reversed; storage wants the old order back, so it is reversed again. In the vector design, `reverse` is built from `snoc`, and lesson 40-05 showed that "reversing twice gives back the batch" is then a statement with no cast. Now prove it.

1. `reverse_snoc`: reversing a batch with `a` put at the end gives `a` in front of the reversed batch. Both sides have the type `Vec α (n + 1)`; say to yourself why before you start.
2. `reverse_reverse`: reversing twice gives back the batch. The step of its induction needs `reverse_snoc`.

You may state lemmas of your own in the `helpers` region. The `:::paper` block of lesson 40-05 has the argument in words; try without it first.

File: `chapters/40-dependent-types/exercises/05-ex3-reverse-twice/ReverseTwice.lean`

Done when: `./prove check 40-05-ex3` prints "goal met: pass".
