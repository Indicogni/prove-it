---
id: 25-mx
tier: mixed
minutes: 20
lesson: 25-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A run-length event log

A sensor sends one status code per second, and long stretches repeat the same code. The event log stores runs instead of single events: a pair (code, how many times in a row), with the newest run at the front, so recording an event touches only the front of the list. `expand` turns the runs back into the events they stand for, oldest first. `Rle.Inv` says a log is well formed: every count is at least 1, and two neighbouring runs never share a code.

1. Read `run`, `expand`, `Rle.push`, `Rle.pushAll` and `Rle.Inv` in the file, and compute `expand` of `Rle.push [(7, 3), (2, 1)] 7` by hand.
2. Prove `expand_push`: recording one event appends it to the events. When a proof gets stuck, read the stuck goal before you change anything: is a fact about `run` missing? If so, state it in the `helpers` region and prove it there.
3. Prove `push_inv`: recording an event keeps a well-formed log well formed.
4. Prove `expand_pushAll`: recording a batch appends the whole batch. Decide what the induction is on, and what must be allowed to change from one step to the next.
5. The statements are locked. The file ends with `push_inv_witness`, supplied, which applies `push_inv` to a real log, so its hypothesis can hold. Delete each `-- GAP` marker when you are done.

File: `chapters/25-refinement/exercises/mx-run-length-log/RunLengthLog.lean`

Done when: `./prove check 25-mx` prints "goal met: pass".
