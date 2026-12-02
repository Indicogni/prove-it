---
id: 34-04-ex2
tier: core
minutes: 9
lesson: 34-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Bounded degrees

Two counts that follow from the handshake lemma. If no vertex of a finite graph has more than `d` neighbours, the graph cannot have many edges: twice the number of edges is at most the number of vertices times `d` (`two_mul_card_edges_le`, GAP `g1`). If every vertex has exactly three neighbours (a *cubic* graph), the number of vertices is even (`card_even_of_cubic`, GAP `g2`). Check the second on a small case first: can you draw a cubic graph on three vertices? On four?

The file has a `helpers` region before the two locked theorems. In this stage of the course you write the statements of your helpers yourself, with the same binders as the locked theorems: `{V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj]`. The lesson's `examples/RegularEdges.lean` is the model for one of them.

The file ends with two witnesses, which you do not edit: the complete graph on four vertices meets the hypotheses of both theorems, so neither theorem is about an empty class of graphs.

What the checker requires: `aesop` and `hint` are turned off. `exact?` stays on, because finding a lemma is part of this exercise, but replace every `exact?` by the line it prints before you are done: a search left in the file is not a proof you have read. If you state a sum yourself, write it in the function form, here `Finset.univ.sum (fun v => …)`; the checker does not yet accept the `∑` notation in lines you write. Delete every `-- GAP` marker when you are done.

File: `math/chapters/34-combinatorics/exercises/04-ex2-bounded-degrees/DegreeBounds.lean`

Done when: `./prove check 34-04-ex2` prints "goal met: pass".
