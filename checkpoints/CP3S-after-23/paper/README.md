---
id: CP3S-paper
tier: checkpoint
minutes: 30
lesson: 22-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 3, Software, paper item: the export stops

This part is graded by you, against `solutions/checkpoints/CP3S-after-23/paper/RUBRIC.md`. Write your answers on paper or in your own notes first, then open the rubric. Do the review (`../review/`) before this part: it uses the review's loop.

A proof written in sentences is how you will explain a result to a reviewer, an incident channel or a student, and it is a different skill from getting Lean to accept one. Here it also does something the checkpoint's Lean files do not: a triple in the tiny language of chapter 22 says nothing about whether a loop stops, and this proof says that it does.

The loop is `exportAll` as you repaired it in the review: keep your repaired `exportAll`, in `../review/PagedExport.lean`, in front of you. This page does not print the repaired loop, because the repair is the answer to the review. Once your review passes, you can compare your repair with the course's, in `solutions/checkpoints/CP3S-after-23/review/PagedExport.lean`.

All three fields of the state, `done`, `total` and `page`, are natural numbers. A *pass* is one run of the loop's body: it checks `done < total` and, if that holds, adds your loop's *step* to `done`, the amount your repaired body adds in one pass. The loop *stops* when the check fails. If your repair is written differently from the course's, the questions below still apply: read "the step" as whatever your body adds.

## 1. The proof, in prose

The claim: from every start state, whatever `done`, `total` and `page` are, the loop stops after at most `total - done` passes. (`total - done` is `Nat` subtraction: 0 when `done` is already at least `total`.)

Write the proof in six to twelve sentences. Lesson 22-03's "deeper" fold names the method: a **measure**, a natural number computed from the state that every pass makes smaller. Name your measure. Say why each pass makes it smaller, by at least how much, and which fact about the state you use for that; then say why a natural number that shrinks at every pass bounds the number of passes. Use words for the arithmetic that `omega` would do silently ("the step is at least 1").

## 2. What the proof leans on

1. The teammate's loop added `page` with no repair. Give a start state where it never stops, and name the sentence of your proof that fails for it.
2. Suppose the three fields were `UInt64` words instead, with your repaired loop unchanged, so that `+` wraps at `2 ^ 64`. Does the loop still stop from every start state? If not, give a total and a page size for which it runs forever from `done = 0`, and name the sentence of your proof that fails. (Hint: pick the page size so that `done` never equals the total, and look at what happens one step below `2 ^ 64`.)
3. The review's triple `export_complete` and your proof answer different questions. In one or two sentences each: what does the triple guarantee, what does your proof guarantee, and what do the two together guarantee for an export that starts at `done = 0`?
