---
id: 25-01-ex1
tier: warm-up
minutes: 5
lesson: 25-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The tombstone square

The file holds the write log of lesson 25-01: the model, the log of entries (newest first), the honest `delete` that writes a tombstone, and the abstraction function `LogStore.view`. The square for `put`, `view_put`, is proved for you. It also adds `modify`, which changes the value under a key with a function `f` if the key has one, for example to bump a counter or rename a value, and its model. Prove four statements.

1. In GAP `g1`, prove `view_delete`, the square for `delete`.
2. In GAP `g2`, prove `get_eq_view`: what `get` answers is what the model holds.
3. In GAP `g3`, prove `view_modify`, the square for `modify`. Here `rfl` is not enough: `modify` reads the key first, and the two sides read it in different ways. Unfold both `modify`s, make the two reads the same with a square you have, then split on the answer. The check asks for `split` in this proof.
4. In GAP `g4`, prove `view_put_delete`, about a `put` followed by a `delete`. Start with `rw` and a square: one rewrite per operation, the outer operation first. The check asks for `rw` in this proof, because composing squares is the move this item practises.
5. Run `./prove check 25-01-ex1`.

File: `chapters/25-refinement/exercises/01-ex1-the-tombstone-square/TombstoneSquare.lean`

Done when: `./prove check 25-01-ex1` prints "goal met: pass".
