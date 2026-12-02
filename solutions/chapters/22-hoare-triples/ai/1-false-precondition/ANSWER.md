<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 22-ai1 · Answer

**Verdict: flawed** (`vacuous-hypotheses`, revealed by a witness hunt).

**Evidence.**

- The proof never looks at the program. After `apply triple_of_wp` and `intro s h`, the goal is the weakest precondition of `refundCmd` for the postcondition, and `h` holds the two checks. Unfolded, they say `s.paid < s.requested` and `s.requested ≤ s.paid`, which contradict each other, so `omega` closes the goal from them alone, without unfolding `refundCmd`.
- No witness exists. A witness is a state that is an over-request and passes validation at once. Every attempt at `pre_witness`, whatever values it names, leaves two goals of which at least one is false: a request above the payment fails `Validated`, and one at or below it fails `Overdraw`.
- `refund_safe_no_start` proves it: `¬ ∃ s : Refund, Overdraw s ∧ Validated s`. So `refund_safe` holds for every program and every postcondition; with `refundCmd` replaced by a program that refunds ten times the amount paid, the same proof still builds (the shape of `demos/EmptyPrecondition.lean`, lesson 22-02). The helper names hide the clash: read definitions, not names.
- The message's argument, "`omega` is a decision procedure, so there is no case it can miss", is about the proof step and says nothing about the statement. There was no case to miss: the precondition admits none. The message also gets the meaning of `Validated` backwards: a request that passes it is not an over-request.

**The fix.** `refund_capped : Triple (fun _ => True) refundCmd (fun s => s.refund ≤ s.paid ∧ s.refund ≤ s.requested)`. Its proof unfolds `refundCmd`, reduces the triple to the weakest precondition, and splits on the condition of the `ite`: when `requested ≤ paid`, the refund is `requested`, at most `paid` by that condition and at most itself; otherwise the refund is `paid`, at most itself and below `requested` by the failed condition. `refund_capped_witness` applies it to a customer who paid 500 cents and asks for 300, and to the finished run that grants 300.

**What the fix still does not establish.** The contract bounds the refund from above only: a program that always refunds 0 meets it too. A complete contract for this rule would also say that a request within the amount paid is granted in full (`s.requested ≤ s.paid → s.refund = s.requested` after the run; lesson 22-02, the weak postcondition). And the triple, like every triple of the chapter, speaks only about runs that finish.
