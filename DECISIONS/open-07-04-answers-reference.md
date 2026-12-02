<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07-04 `--reference` on an `ANSWERS.toml` item

Status: resolved 2026-12-01 by the chapter 07 fixer (note below). Before: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-12-01 by the 07-04 lesson builder. Not blocking: the item ships the workaround below.

## Evidence

`chapters/07-equality/exercises/04-st-the-rewrite-behind-the-fence/` is a read-the-state item with a proof file and an `ANSWERS.toml` (one question, `[why]`). `./prove check 07-04-st --reference` grades the protected `solutions/…/ANSWERS.toml` as if it were the learner's file (`Prove.checkItem`, `learnerAnswers := if opts.reference then answers …`), so two features of the protected format, both documented in `tools/Prove/Audit.lean`, fail the reference run:

1. A list of accepted answers, `answer = ["c", "C"]`: the learner-side reader (`answerOf`, `strOf?`) reads only strings, so the list reads as empty and the run prints "starter state: no answer yet; write one for why".
2. A remediation lesson, `lesson = "07-04"`: the learner-side field check prints "syntax-lints: `why.lesson` is not a field of an answer; keep `answer` only".

The planted selftest item `tools/selftest/course/…/06-ex3-answers` uses both features, so its own `--reference` run would hit the same findings.

## What the chapter does now

The protected file holds one string, `answer = "c"`, and no `lesson`. The README asks for "the lowercase letter". `./prove check 07-04-st --reference` then prints "goal met: every answer matches the protected answers (1 question)".

## Request

With `--reference`, compare the protected answers with themselves (or skip the learner-side field check and take the first accepted answer), so that answer lists and `lesson` work in reference runs. The chapter then restores `answer = ["c", "C"]` and `lesson = "07-04"`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221). Restore `answer = ["c", "C"]` and `lesson = "07-04"`.

**Chapter 07 fixer, 2026-12-01: resolved.** The protected file gives `answer = ["c", "C"]` and `lesson = "07-04"`; the README asks for "the letter" (no longer "the lowercase letter"). `./prove check 07-04-st --reference` meets the goal.
