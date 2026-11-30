<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 05 paper item: the law that needs a case split

This part is graded by you, against "05-gate paper rubric" in
`chapters/05-connectives/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. Fill in the blanks

The claim: for any propositions `p` and `q`, if `p` and `q` do not both hold, then `p` fails or
`q` fails. In symbols: from `¬(p ∧ q)`, conclude `¬p ∨ ¬q`. This is the theorem
`not_or_not_of_not_and` of `DeMorgan.lean`.

> **Proof.** Assume `p` and `q` do not both hold. Either `p` holds or it does not
> (\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_). If `p` holds, \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ ;
> so `¬q`, and the right side holds. If `¬p`, the left side holds. ∎

Write the two missing pieces: the name of the principle in the brackets, and the sentence that
explains why `q` must fail once `p` holds.

## 2. Why choosing a side first fails

Open `chapters/05-connectives/demos/ClassicalStuck.lean`, or run

```
./prove goals chapters/05-connectives/demos/ClassicalStuck.lean
```

That proof starts with `left`: it promises `¬p` before it knows anything about `p`. In two or
three sentences, say what goal is left at the end, why nothing in the context can close it, and
what information the proof was missing at the moment it chose a side.

## 3. Why a case split on divisibility needs no classical axiom

Open `chapters/05-connectives/examples/DecidedSplit.lean` and `examples/UndecidedSplit.lean`.
Each proves a statement by contraposition with the same lines, `intro`, then `by_cases`, then one
line per case: once with the split on `3 ∣ n`, once with the split on the arbitrary proposition
`signedIn`. Run `./prove axioms` on both files and compare the two lists. In two or three
sentences, say why the split on `3 ∣ n` does not need `Classical.choice`, and what that tells you
about the `by_cases hp : p` that `not_or_not_of_not_and` starts with.
