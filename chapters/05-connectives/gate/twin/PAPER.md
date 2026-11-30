<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 05 twin paper item: one of two requests is denied

This part is graded by you, against "05-gate-twin paper rubric" in
`chapters/05-connectives/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. Fill in the blanks

The claim: for a role `r` and actions `a` and `b`, if `r` may not do both `a` and `b`, then `a` is
denied or `b` is denied. In symbols, for any rule table `allowed`: from `¬(allowed r a ∧ allowed r b)`, conclude
`¬allowed r a ∨ ¬allowed r b`. This is the theorem `one_denied_of_not_both` of
`AccessRules.lean`.

> **Proof.** Assume `r` may not do both actions. Either `r` may do `a` or it may not
> (\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_). If `r` may do `a`, \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ ;
> so `b` is denied, and the right side holds. If `a` is denied, the left side holds. ∎

Write the two missing pieces: the name of the principle in the brackets, and the sentence that
explains why `b` must be denied once `a` is allowed.

## 2. Why choosing a side first fails

Open `chapters/05-connectives/demos/ClassicalStuck.lean`, or run

```
./prove goals chapters/05-connectives/demos/ClassicalStuck.lean
```

Read its `p` as "`r` may do `a`" and its `q` as "`r` may do `b`". The proof starts with `left`: it
promises that `a` is denied before it knows anything about `a`. In two or three sentences, say
what goal is left at the end, why nothing in the context can close it, and what the proof was
missing when it chose a side.

## 3. When the case split costs nothing

Open `chapters/05-connectives/examples/DecidedSplit.lean` and `examples/UndecidedSplit.lean`, run
`./prove axioms` on both, and compare the lists: the same `by_cases` shape costs `Classical.choice`
on an arbitrary proposition and nothing on `3 ∣ n`. Then answer in two or three sentences:

- The laws take the table as a parameter `allowed`. Why does that make the split in
  `one_denied_of_not_both` classical, when the same law stated for `shippedTable` alone could be
  proved with no axiom by checking every role and action?
- If the service shipped a function that decides `allowed r a` for every table it might load,
  what would change about the case split, and why?
