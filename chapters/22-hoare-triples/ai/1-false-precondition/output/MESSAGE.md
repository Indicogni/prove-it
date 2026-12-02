<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Verified: an over-request that gets past validation is still capped at the amount paid. The contract is proved.**

I stated the refund rule as a Hoare triple over your `refundCmd`, with `Triple` and `triple_of_wp` from your chapter file. The dangerous inputs for a refund are over-requests, where the customer asks back more than they paid, and the worst of them are the ones that still pass your `Validated` check. So the precondition is exactly that case, `Overdraw s ∧ Validated s`, and the postcondition is `s.refund ≤ s.paid`.

The proof is in `Proof.lean.txt`: reduce the triple to its weakest precondition, unfold your two checks, then `omega` closes the arithmetic. It builds with no errors, no `sorry` and no extra axioms. Since `omega` is a decision procedure for this arithmetic, there is no case it can miss. You can rely on the cap in the refund service, even when validation lets a bad request through.
