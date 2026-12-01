<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 09 paper item: every element is at most the maximum

This part is graded by you, against "09-gate paper rubric" in
`chapters/09-recursion-and-specs/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric. Write in sentences, the way you would explain the proof to a
teammate who has not seen Lean.

## 1. The proof in prose

The claim: for every number `x`, every list `xs` and every `z` in the list `x :: xs`,
`z ≤ maxList x xs`. This is the theorem `le_maxList` of `MaxAndLog.lean`, the upper-bound half
of the specification.

Write a proof by induction on `xs`, in prose. Say:

- what the base case claims, for the empty list, which elements `z` can be, and why each one is
  at most `maxList x []`;
- what the induction hypothesis says, word for word, including the words "for every `x`";
- what the step case claims for the list `y :: ys`, and the three places an element `z` of
  `x :: y :: ys` can sit;
- how `maxList x (y :: ys)` opens, the two cases of its test `x ≤ y`, and in each case which
  number you give the hypothesis as its first argument, and why that number.

## 2. Why `x` must stay general

Suppose a proof starts `induction xs` and keeps `x` fixed. In three or four sentences, say what
the induction hypothesis then says, which call of `maxList` the step meets in the case `x ≤ y`,
and why the two do not match. Then say what `generalizing x` changes.

## 3. Why both halves

`maxList_mem` (membership) says the result is in the list; `le_maxList` (upper bound) says every
element is at most the result. In two or three sentences, describe a function of `x` and `xs`
that meets membership and not the upper bound, and one that meets the upper bound and not
membership.
Then say why the two halves together leave only the largest element: if a number `m` is in the
list and every element is at most `m`, which number must `m` be?
