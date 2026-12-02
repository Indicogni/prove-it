---
id: 22-mx
tier: mixed
minutes: 15
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The total of a batch

A billing job adds up a batch of charges, in cents. `batchTotal` is that job in the chapter's tiny language: it sets the running total `acc` and the index `i` to zero, then adds one cell per pass of its loop. What the answer should be is said a second way, by `total`, a recursive function on the list (`total [] = 0`, and `total (x :: xs) = x + total xs`). The file also supplies `sumFirst a i`, the total of the first `i` cells of `a`, which is recursive on the index.

1. Prove `batchTotal_correct`: every run of `batchTotal` that finishes ends with `acc` equal to `total` of the batch. The loop needs an invariant; `sumFirst` is there to help you write it.
2. Prove `sumFirst_length`: the first `a.length` cells of `a` add up to `total a`. This is the bridge between the loop's view of the batch, cell by cell from the front, and the specification's view, head and tail.
3. The bridge needs a fact about `sumFirst` on a list `x :: xs` that holds for every index. State it as a lemma of your own in the `helpers` region, and prove it first.

File: `chapters/22-hoare-triples/exercises/mx-batch-total/BatchTotal.lean`

Done when: `./prove check 22-mx` prints "goal met: pass".
