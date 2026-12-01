---
id: 11-04-ex2
tier: core
minutes: 9
lesson: 11-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A day of withdrawals

`spend balance cost` pays `cost` from a wallet when it holds enough, and refuses the payment otherwise (the payment of lesson 11-01, as fixed there). `spendAll balance costs` pays a list of purchases in order. The promise `spendAll_le`: a day of purchases never leaves the wallet with more than it started with.

"A day of refunds" in lesson 11-04 (`examples/RefundAll.lean`) has the same induction, generalizing `balance`, with one difference that matters. There the bound was the fixed cap, and `ih` asked for a proof that the new balance is within it. Here the bound moves: it is the balance you started with, so `ih` takes no proof, and copying the refund's `exact ih … step` fails.

1. Write the proof of `spendAll_le` top-down. When the step needs a fact that neither `ih` nor the definition of `spendAll` gives, write it as `have step : … := by sorry` and finish the case around it. Run `./prove check 11-04-ex2`: the only `sorry` left should be inside `step`.
2. Move that fact into the `helpers` region as a lemma of its own, called `spend_le`, with only the hypotheses its proof needs, and prove it.
3. Use `spend_le` in the step instead of `step`, and delete the `have`. The check requires that `spendAll_le` uses `spend_le`.

Repo path: `chapters/11-stuck/exercises/04-ex2-a-day-of-withdrawals/Withdrawals.lean`

Done when: `./prove check 11-04-ex2` prints "goal met: pass".
