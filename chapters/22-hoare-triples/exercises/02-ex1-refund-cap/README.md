---
id: 22-02-ex1
tier: warm-up
minutes: 5
lesson: 22-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The refund cap

A refund handler grants what the customer asks back, but never more than what they paid. `refundCmd` is that rule in the chapter's tiny language: one `Cmd.ite` with an assignment in each branch.

1. Prove `refund_capped`: after `refundCmd`, the refund is at most what was paid, whatever the request. The first two lines, `apply triple_of_wp` and `intro s _`, are supplied.
2. Follow the shape of `charge_capped` in lesson 22-02: compute the weakest precondition with `simp only`, split on the condition, and close each case. Put the cursor after each line and read the goal before you write the next one.

File: `chapters/22-hoare-triples/exercises/02-ex1-refund-cap/RefundCap.lean`

Done when: `./prove check 22-02-ex1` prints "goal met: pass".
