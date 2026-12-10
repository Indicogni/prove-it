<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 11 twin paper item: Part 2 in prose

This part is graded by you, against "11-gate-twin paper rubric" in `chapters/11-stuck/HINTS.md`.
Write it after you have filled `ANSWERS.toml` and the file passes. Write your answers in your own
`NOTES.md` (`./prove notes 11`) or on paper, then open the rubric.

## 1. A bound on `loadsIn`, proved in prose

`loadsIn` is defined by two equations: `loadsIn c 0 = 0`, and
`loadsIn c (n + 1) = addLoad (loadsIn c n) c`, where `addLoad level c` adds 3 when
`level + 3 ≤ c` and otherwise returns `level`.

Claim: for every capacity `c` and every number `n` of loads offered,

> loadsIn c n ≤ c.

Write a proof by induction on `n` in plain prose, without Lean. Say what the base case claims and
why it holds. In the step, say what you assume, what you must show, and split on whether the next
load fits; in each case, say which branch of `addLoad` applies and why the bound still holds. Say
where your proof uses the assumption.

## 2. Why the first attempt was stuck, and which kind it was

Before you had that bound, `unfold room` followed by `omega` failed on `loadsIn_room`. Run it once
more and read the message. In two or three sentences: which term did `omega` treat as an atom,
what values of that atom does `omega`'s message allow, and why does no real bin reach them?

Then name the kind of stuck, and defend it with the criterion of lesson 11-01 (on
Mathematics express, the fold "Which of the four kinds is it?" in lesson 11-03) that separates
"what the proof carries is too weak" from "a missing lemma": was the statement that allowed those
values one the proof carries from step to step, so that the repair changes what you prove? Or was
it a term the tactic knows nothing about, so that the repair supplies a fact about that term?

## 3. One sentence per part

For each of Parts 1 and 3, write one sentence that names the kind of stuck and the evidence for
it: for Part 1 the input on which the teammate's claim fails, and what `mid` returns there; for
Part 3 the inputs on which the teammate's `chargeWithReserve` breaks `charge_refused`, and what the
bucket does there.
