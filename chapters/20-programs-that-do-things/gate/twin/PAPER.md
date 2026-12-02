<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 20 twin paper item: why `parse` only says `ok` to a valid log line

This part is graded by you, against "20-gate-twin paper rubric" in
`chapters/20-programs-that-do-things/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric. Write in sentences, the way you would explain the proof to a
teammate who has not seen Lean.

## 1. The proof in prose

The claim: for every list of tokens `ts` and every log line `l`, if `parse ts = Except.ok l`,
then `l.Valid`. This is the theorem `parse_ok_valid` of `LogLineCheck.lean`: whatever the validator
accepts has a status code from 100 to 599 and a latency of at most 60000 milliseconds.

Write the proof in prose. Say:

- where the result of `parse ts` comes from, and why the loop in `collect` plays no part in this
  proof (what do you need to know about `collect ts`, and what can you leave unknown?);
- the branches of `check`, in the order it tests them, and what each one returns;
- for each branch that returns an error, why the hypothesis `parse ts = Except.ok l` cannot hold
  there;
- in the one branch that returns `ok`, which log line it returns, what that tells you about `l`,
  and which test of `check` gives each of the three parts of `l.Valid`.

## 2. What the theorem does not say

In three or four sentences: does `parse_ok_valid` say that `parse` accepts every valid log line?
Does it say that the status in `l` is the one in the last `status=` token of the line? Which of
the other five theorems of the gate speaks to each question, if any?

## 3. Where the proof stops

A log line on disk is text. Name the steps between that text and the list `ts` that this proof
starts from, and say for each one whether anything in `LogLineCheck.lean` covers it.
