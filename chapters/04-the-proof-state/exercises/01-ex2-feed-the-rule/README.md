---
id: 04-01-ex2
tier: core
minutes: 8
lesson: 04-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Feed the rule

The share service's rules sit in the context as hypotheses whose types are arrows. A rule of type `member → canView` is a function: give it a proof of `member`, and it gives back a proof of `canView`. Fill both GAPs.

1. `may_view_link`: two rules end in `canView`, `viewRule : member → canView` and `linkRule : linkUser → canView`, and the context holds one fact, `hLink : linkUser`. Read the input type of each rule and call the one the context can feed.
2. `may_comment`: `commentRule : canView → verified → canComment` takes two inputs, a proof of `canView` and then a proof of `verified`. The context has `hVerified : verified` but no proof of `canView`. Build one first, from another rule and a fact, and pass it in.

Each answer is one `exact` line. In `may_view_link` the rule you do not call stays unused, and the editor warns about it; that is expected.

Each theorem has its own witness at the end of the file, as in 04-01-ex1: the theorem applied to concrete truth values, so that the hypotheses are known to hold together. `./prove check` proves it once your proofs are done.

This is the code variant. The math variant, 04-01-ex2m, practises the same skill on divisibility; do either.

Repo path: `chapters/04-the-proof-state/exercises/01-ex2-feed-the-rule/FeedTheRule.lean`

Done when: `./prove check 04-01-ex2` prints "goal met: pass".
