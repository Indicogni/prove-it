---
id: rep-05
tier: rep
minutes: 10
lesson: 07-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-05: rw with ← and at

**The skill.** `rw [h]` with `h : a = b` replaces `a` by `b` in the goal; `rw [← h]` replaces `b` by `a`, right to left; `rw [h] at h'` rewrites the hypothesis `h'` instead of the goal (lessons 07-02 and 07-03, in that order). Choosing the direction is the whole skill: look at what the goal contains, and at which side of the equation matches it. On paper: "since the price is the cost plus margin, what holds of twice the cost plus margin is what holds of twice the price", and "put 40 for the stock in what we know about what is left".

**The task.** `PriceTags.lean` has two theorems. In `tag_from_cost` the goal is about `2 * (cost + margin)` and the hypothesis `ht` is about `2 * price`: the hypothesis `hp` says `price = cost + margin`, so one rewrite of the goal from right to left, `cost + margin` into `price`, makes `ht` fit. In `stock_left`, rewrite the hypothesis `hl` instead of the goal. Both proofs must use `rw`; `omega`, `simp`, `subst`, `calc` and `rwa` are switched off, and so is the other route in each theorem: `rw … at` in `tag_from_cost`, a rewrite of the goal in `stock_left`. (`rw [hp.symm]` is the same move as `rw [← hp]`, and is accepted.) Predict the goal after each `rw` before you run it.

File: `drills/reps/05-rw-backward-and-at/PriceTags.lean`

Done when: `./prove check rep-05` prints "goal met: pass".
