---
id: 22-05-st
tier: read-state
minutes: 8
lesson: 22-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The conditions vcgen wrote

Experimental lesson: this item is on no path, and nothing depends on it. `demos/VcgenLoop.lean` proves the total of a batch of latencies with `vcgen` and the invariant `fun pref _ s => s = pref.sum`. Read what `vcgen` hands back:

```sh
./prove goals chapters/22-hoare-triples/demos/VcgenLoop.lean:<line>
```

with `<line>` the line number of a `vcgen invariants` line; without it the command lists every line of the file.

Or open the demo in the editor and put the cursor at the end of the `vcgen invariants` line of each theorem.

1. In `ANSWERS.toml`, next to this README, answer the three questions: how many goals the `vcgen` step of `totalLatency_spec` leaves, which obligation of `loop_rule` (start, step or finish) has no goal of its own there, and how many goals the `vcgen` step of `totalLatency_weak` leaves.
2. In `LatencyConditions.lean`, prove the three obligations for the real invariant, written as ordinary theorems: `inv_start`, `inv_step` and `inv_finish`. You need no `vcgen` here; the statements are locked. `inv_finish` will look as if there is nothing to prove: its conclusion is its hypothesis, restated. That is the shape of a condition `vcgen` can close by itself, which is why one obligation of the loop rule had no goal of its own after the `vcgen` step.

Repo path: `chapters/22-hoare-triples/exercises/05-st-the-conditions-vcgen-wrote/`

The engine cannot yet decide the tactic policy of a lesson that no path includes, so a finished file passes every check but that one, and the grader reports it as the expected verdict below. It will report "goal met: pass" once the engine can decide the policy.

Done when: `./prove check 22-05-st` prints "goal met: policy lesson 22-05 is on no path".
