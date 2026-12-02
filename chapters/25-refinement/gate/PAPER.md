<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 25 paper item: every reply of the memo is the real price

This part is graded by you, against "25-gate paper rubric" in `chapters/25-refinement/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then open the rubric.

## 1. The square, in words

Before the proof: which clause of your `spec` is the square for reads, and what are its two paths? Say it in one or two sentences, naming the model (`shippingCost`), the implementation (`Memo.quote`), and what `Memo.view` stands for.

## 2. The proof, in prose

`spec_ref` is about one quote. The service makes many: it starts with the empty memo, and each quote returns a price and the memo that the next quote uses. For a list of weights `g1, g2, …, gn`, quote them one after another from the empty memo, passing each new memo on.

The claim: every price returned in that run is `shippingCost` of the weight asked about.

Write a paper proof of six to ten sentences. Use only two facts, the ones your Lean proofs established: the empty memo satisfies the invariant (`empty_inv`), and one quote on a memo that satisfies the invariant returns the real price and a memo that satisfies the invariant again (the first two clauses of your `spec`). Say what you prove by induction (it is a statement about the memo before each quote, not about the prices), what the base case is, and what the step uses. Say at the end where the invariant was needed: which reply could be wrong if a memo that broke the invariant ever appeared.

The same shape, one square per operation and an induction to cover every sequence, is how lesson 25-01 went from `view_apply` to `view_run`.

## 3. What the statement leaves out

1. A teammate changes the eviction: on a miss with a full memo, drop the newest pair instead of the oldest. Does your `spec` still hold for the changed `quote`? Say why in two sentences, and name one way a user could still tell the two versions apart.
2. Another teammate proposes to drop the third clause of `spec` ("the new memo has the price of that weight on hand"), because "the first clause already says every answer is right". Give a `quote` that meets the first two clauses and fails the third, and say what a user of the service would notice.
