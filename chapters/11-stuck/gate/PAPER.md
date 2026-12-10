<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 11 paper item: Part 3 in prose

This part is graded by you, against "11-gate paper rubric" in `chapters/11-stuck/HINTS.md`.
Write it after you have filled `ANSWERS.toml` and the file passes. Write your answers in your own
`NOTES.md` (`./prove notes 11`) or on paper, then open the rubric.

## 1. A bound on `admitMany`, proved in prose

`admitMany` is defined by two equations: `admitMany c 0 = 0`, and
`admitMany c (n + 1) = admitCar (admitMany c n) c`. Use your corrected `admitCar`.

Claim: for every capacity `c` and every number `n` of cars that ask to enter,

> admitMany c n ≤ c.

Write a proof by induction on `n` in plain prose, without Lean. Say what the base case claims and
why it holds. In the step, say what you assume, what you must show, and split on whether the
garage still has a free space; in each case, say which branch of `admitCar` applies and why the
bound still holds. Say where your proof uses the assumption.

## 2. Why the first attempt was stuck, and which kind it was

Before you had that bound, `unfold spaceLeft` followed by `omega` failed on `admitMany_fill`.
Run it once more and read the message. In two or three sentences: which term did `omega` treat as
an atom, what values of that atom does `omega`'s message allow, and why does no real garage reach
them?

Then name the kind of stuck, and defend it with the criterion of lesson 11-01 (on
Mathematics express, the fold "Which of the four kinds is it?" in lesson 11-03) that separates
"what the proof carries is too weak" from "a missing lemma": was the statement that allowed those
values one the proof carries from step to step (an induction hypothesis or an invariant you
wrote), so that the repair changes what you prove? Or was it a term the tactic knows nothing
about, so that the repair supplies a fact about that term? Say which, and why.

## 3. One sentence per part

For each of Parts 1 and 2, write one sentence that names the kind of stuck and the evidence for
it: for Part 1 the input on which the teammate's `admitCar` breaks `admitCar_le`, and what the
garage does there; for Part 2 the input on which the teammate's claim fails, and whether
`spaceLeft` does what a garage should on that input.
