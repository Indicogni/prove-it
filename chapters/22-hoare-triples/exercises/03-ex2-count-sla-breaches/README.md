---
id: 22-03-ex2
tier: core
minutes: 8
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the SLA breaches

The monitoring job from exercise 22-01-ex2 is back, written for you as `countSlow`: it counts the request latencies in a batch that are above a limit, the SLA (service-level agreement) threshold. It sets `i` and `count` to 0, then, while `i < arr.length`, adds one to `count` when the cell at `i` is above `limit`, and moves `i` on. A dashboard divides `count` by the batch size, so the count must never exceed it.

1. Prove `count_le_length` in GAP `g1`: every finished run ends with `count ≤ arr.length`, whatever the batch and the limit.
2. You choose the invariant. The postcondition alone does not survive a pass; ask what `count` is bounded by in the middle of the batch, and what stops `i` from running past the end.
3. The program is an assignment followed by a loop: cut it with `seq_rule`, the invariant as the middle condition, then use `triple_of_wp` for the first half and `loop_rule` for the second.

The file is `chapters/22-hoare-triples/exercises/03-ex2-count-sla-breaches/SlaBreaches.lean`.

Done when: `./prove check 22-03-ex2` prints "goal met: pass".
