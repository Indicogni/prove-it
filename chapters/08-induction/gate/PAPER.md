<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 08 paper item: the running sum

This part is graded by you, against "08-gate paper rubric" in
`chapters/08-induction/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric. Write in sentences, the way you would explain the proof to a teammate who has
not seen Lean.

## 1. The proof in prose

The claim: for every list of amounts `xs` and every starting sum `acc`,
`totalAcc xs acc = total xs + acc`. This is the theorem `totalAcc_eq` of `Ledger.lean`.

Write a proof by induction on `xs`, in prose. Say:

- what the base case claims, for the empty list, and why it holds (which equation of which
  definition you use);
- what the induction hypothesis says, word for word, including the words "for every starting
  sum";
- what the step case claims for a list `x :: rest` (`::` is read "cons") and a starting sum `acc`,
  which starting sum you give the hypothesis, and why that one;
- the arithmetic that finishes the step.

## 2. Why `acc` must stay general

Suppose a proof starts with `intro acc`, or keeps `acc` fixed some other way, before the
induction. In three or four sentences, say what the induction hypothesis then says, which
starting sum the step needs it for, and why the two do not match. Then say what changes when the
statement keeps `acc` general (`induction xs generalizing acc`, or `revert acc` first).

## 3. Why the service's statement comes second

`totalFast_eq` is the statement the service cares about: it starts at zero. In two or three
sentences, say why a direct induction on `totalFast_eq` gets stuck, and why proving the more
general `totalAcc_eq` first is the easier route, even though it claims more.
