---
id: 25-02-ex1
tier: warm-up
minutes: 5
lesson: 25-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Slots in range

The file holds the ring buffer of lesson 25-02: `wrapAdd`, `RingBuf` with `new` and `push`, the abstraction function `view`, the invariant `Inv`, the model `Model.push`, and the square for `push`, `view_push`, which is proved for you. The statements are supplied; write three proofs.

1. In GAP `g1`, prove `wrapAdd_succ`: one slot past `i`, then `t` more, is the slot `t + 1` places after `i`. This is the slot arithmetic of `pop`, which moves `head` on by one slot. Unfold `wrapAdd`; the goal then holds three `if`s. Split them, and before you close the cases, count them in the Infoview. The check asks for `split` in this proof, because reading the cases is the move this item practises.
2. In GAP `g2`, prove `view_new`: a new buffer with at least one slot stands for the empty queue. This is the start condition of refinement.
3. In GAP `g3`, prove `view_push_empty`: on every buffer that satisfies `Inv` and holds no items, one push stands for the one-item queue. Rewrite with the square for `push` (its hypothesis is `h`), show that the old view is the empty list, and finish what the model's `push` computes; `Inv` says the buffer has at least one slot. The check asks for `rw` and for `view_push` in this proof: applying a proved square is the point.
4. Run the check. The two witnesses at the end of the file apply `wrapAdd_succ` and `view_push_empty` at values where every hypothesis holds (8 slots with the head at slot 7, and a new buffer of one slot), so neither theorem is true only because its hypotheses can never hold.

File: `chapters/25-refinement/exercises/02-ex1-slots-in-range/SlotsInRange.lean`

Done when: `./prove check 25-02-ex1` prints "goal met: pass".
