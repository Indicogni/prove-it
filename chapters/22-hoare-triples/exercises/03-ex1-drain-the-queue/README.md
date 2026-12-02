---
id: 22-03-ex1
tier: warm-up
minutes: 5
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Drain the queue

A worker takes jobs off a queue one at a time: `while pending > 0 do (pending := pending - 1; done := done + 1)`. Before it starts, nothing is done and the whole batch of `total` jobs is pending; when it stops, the whole batch should be done. The invariant is "every job is either pending or done": `pending + done = total`.

1. Read `drain_done`. `apply loop_rule _ (fun s => s.pending + s.done = s.total) _` names the invariant, and the start and finish bullets are proved for you.
2. Fill GAP `g1`, the step: from `hinv` (the invariant) and `ht` (the condition, `s.pending > 0`), show that one pass of the body keeps the invariant. The goal is a `wp` of the body; push the two assignments through first, as in lesson 22-03.
3. Do not change the witness at the end of the file: it runs a batch of three jobs through your theorem. The witness is not about its conclusion, which `decide` could check alone: its point is that the theorem's hypotheses, the precondition and the run, hold for one real input, so the theorem is not true only because they never hold.

The file is `chapters/22-hoare-triples/exercises/03-ex1-drain-the-queue/DrainQueue.lean`.

Done when: `./prove check 22-03-ex1` prints "goal met: pass".
