---
id: 20-mx
tier: mixed
minutes: 15
lesson: 20-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The slowest response

A monitoring job keeps the latencies of the last requests, in milliseconds (the time from request to response), and reports the slowest with a `for` loop, `maxLatency`. A report deserves the name "maximum" when two facts hold. Prove both, and show that the hypothesis of the second can be met.

1. `le_maxLatency`: no sample is above the report. `∀ x ∈ s, …` is read "for every x in s, …".
2. `maxLatency_attained`: when the batch is not empty, some sample is at least the report. `≠` is read "is not equal to" (typed `\ne`), and `∃ x ∈ s, …` is read "there is an x in s such that …". Ask yourself what the loop reports for an empty batch, and why the statement needs `h`.
3. `maxLatency_attained_witness`: the batch `#[120, 340, 95]` meets that hypothesis. The `apply` line is supplied; show the batch is not empty.

You may state lemmas of your own in the `helpers` region, above the locked theorems. The statements and `maxLatency` are locked.

Repo path: `chapters/20-programs-that-do-things/exercises/mx-slowest-response/MaxLatency.lean`

Done when: `./prove check 20-mx` prints "goal met: pass".
