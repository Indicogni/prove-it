<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 20 paper item: why `parse` only says `ok` to a valid config

This part is graded by you, against "20-gate paper rubric" in
`chapters/20-programs-that-do-things/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric. Write in sentences, the way you would explain the proof to a
teammate who has not seen Lean.

## 1. The proof in prose

The claim: for every list of entries `es` and every config `c`, if `parse es = Except.ok c`, then
`c.Valid`. This is the theorem `parse_ok_valid` of `ConfigCheck.lean`: whatever the validator
accepts has a port from 1 to 65535 and at most 10 retries.

Write the proof in prose. Say:

- where the result of `parse es` comes from, and why the loop in `collect` plays no part in this
  proof (what do you need to know about `collect es`, and what can you leave unknown?);
- the branches of `check`, in the order it tests them, and what each one returns;
- for each branch that returns an error, why the hypothesis `parse es = Except.ok c` cannot hold
  there;
- in the one branch that returns `ok`, which config it returns, what that tells you about `c`,
  and which test of `check` gives each of the three parts of `c.Valid`.

## 2. What the theorem does not say

In three or four sentences: does `parse_ok_valid` say that `parse` accepts every valid config
file? Does it say that the port in `c` is the one on the last `port=` line of the file? Which of
the other five theorems of the gate speaks to each question, if any?

## 3. Where the proof stops

The config file on disk is text. Name the steps between that text and the list `es` that this
proof starts from, and say for each one whether anything in `ConfigCheck.lean` covers it.
