<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 08 twin paper item: the running sum of copies

This part is graded by you, against "08-gate-twin paper rubric" in
`chapters/08-induction/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric. Write in sentences, the way you would explain the proof to a teammate who has
not seen Lean.

## 1. The proof in prose

The claim: for every `b`, every number of steps `n` and every starting value `acc`,
`timesAcc b n acc = times b n + acc`. This is the theorem `timesAcc_eq` of `MulLoop.lean`.

Write a proof by induction on `n`, in prose. Say:

- what the base case claims, for `n = 0`, and why it holds (which equations of which definitions
  you use);
- what the induction hypothesis says, word for word, including the words "for every starting
  value";
- what the step case claims for `k + 1` and a starting value `acc`, which starting value you give
  the hypothesis, and why that one;
- the facts about addition that finish the step.

## 2. Why `acc` must stay general

Suppose a proof starts with `intro acc`, or keeps `acc` fixed some other way, before the
induction. In three or four sentences, say what the induction hypothesis then says, which
starting value the step needs it for, and why the two do not match. Then say what changes when the
statement keeps `acc` general.

## 3. Why the statement that starts at 0 comes second

`timesAcc_zero` is the statement a caller of the loop cares about. In two or three sentences, say
why a direct induction on `timesAcc_zero` gets stuck, and why proving `timesAcc_eq` first is the
easier route, even though it claims more.
