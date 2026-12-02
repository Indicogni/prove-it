<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 25 twin paper item: every lookup after a run of inserts is right

This part is graded by you, against "25-gate-twin paper rubric" in `chapters/25-refinement/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then open the rubric.

## 1. The proof, in prose

`spec_ref` is about one insert. The service makes many: it starts with the empty set and inserts ids `x1, x2, …, xn`, one after another. Then it asks `contains y`.

The claim: `contains y` answers `true` exactly when `y` is one of `x1, …, xn`.

Write a paper proof of six to ten sentences. Use only the facts your Lean proofs established: the empty set satisfies the invariant (`empty_inv`), one insert keeps the invariant and adds exactly `x` to the view (your `spec`), and on a set that satisfies the invariant `contains` agrees with the view (`contains_eq_view`). Say what you prove by induction on the number of inserts (it is a statement about the set after `k` inserts: two facts, not one), what the base case is, and what the step uses. Say at the end where the invariant was needed.

## 2. The erase that stops early

`eraseList x` walks the list and removes the first id equal to `x`, then stops; it also stops at the first id larger than `x`.

1. Under the invariant, why is it enough to remove the first copy? Answer in two sentences.
2. Give a list that breaks the invariant on which `erase` followed by `contains` gives a wrong answer, and say which answer is wrong.
