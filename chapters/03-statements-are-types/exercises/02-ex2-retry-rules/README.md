---
id: 03-02-ex2
tier: core
minutes: 8
lesson: 03-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Retry rules

The retry policy of an HTTP client, as statements and rules. `serverBusy` says the server answered "503 Service Unavailable"; `idempotent` says the request has the same effect when sent twice (a GET, say); `mayRetry` says the client may send it again; `scheduled` says a retry is on the client's schedule. A rule such as `retryRule : serverBusy → mayRetry` is a proof of an arrow, so it is a function: `retryRule hBusy` is a proof of `mayRetry`. Fill the three GAPs, each with one term (or `by exact` and the term).

1. `scheduled_now`: from `hBusy : serverBusy` and the two rules, prove `scheduled`. Feed `hBusy` to one rule, and feed what comes out to the other.
2. `retry_and_idempotent`: prove the pair `mayRetry ∧ idempotent`. Its first half comes out of a rule; its second half is a hypothesis.
3. `busy_then_scheduled`: there is no `hBusy` now. Prove the rule `serverBusy → scheduled`, a function from proofs of `serverBusy` to proofs of `scheduled`.

Each theorem has a **witness** at the end of the file: the theorem applied with every statement set to `True`. Each rule then reads `True → True` and is proved by `fun h => h`, and `hBusy` reads `True` and is proved by `trivial`, the two proofs of this lesson. A theorem whose hypotheses can never all hold says nothing, like `even_step` at `n = 3` in the lesson; the witness shows that yours can. `./prove check` proves it once your proofs are done.

This file models the policy layer only: `serverBusy` and the other names are bare statements, assumed or not. Tying `serverBusy` to a real check of a status code, such as `isSuccess`, comes later, when chapter 09 writes specifications about functions.

This is the code variant. The math variant, 03-02-ex2m, practises the same skill on parity; do either.

Repo path: `chapters/03-statements-are-types/exercises/02-ex2-retry-rules/RetryRules.lean`

Done when: `./prove check 03-02-ex2` prints "goal met: pass".
