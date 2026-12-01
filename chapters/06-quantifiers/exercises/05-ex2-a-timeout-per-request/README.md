---
id: 06-05-ex2
tier: core
minutes: 8
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A timeout per request

A request is a number `r`, and `cost r` is its cost in milliseconds. You do not know what `cost` is: the theorem has to hold for every cost function.

1. Prove `per_request_budget`: for every request there is a timeout at least as large as its cost. After `intro r` you know the request `r`, but not a single number for its cost. Choose a timeout written in terms of `r`.
2. Prove `nightly_has_one`: one timeout covers every request in the batch `nightly`. Here the order is `∃ t, ∀ r ∈ nightly`: you choose `t` first, and it must serve the whole batch.
3. In `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` if it is missing), under 06-05, write one sentence on why the first theorem cannot use one fixed number, and the second can.

Put the cursor after `intro r` to see the goal before you write the first answer.

File: `chapters/06-quantifiers/exercises/05-ex2-a-timeout-per-request/TimeoutPerRequest.lean`

Done when: `./prove check 06-05-ex2` prints "goal met: pass".
