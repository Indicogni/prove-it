<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07-03 `--reference` does not grade a read-the-state item's ANSWERS.toml

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: workaround dropped 2026-12-01 by the chapter 07 fixer (note below); engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-12-01 by the 07-03 lesson builder. Not blocking: the answers were checked by a learner walk on a scratch copy.

## Evidence

`./prove check 07-03-st --reference` grades the protected `SlotLeftBehind.lean` ("goal met: pass") but reports the item's `ANSWERS.toml` as "starter state: no answer yet; write one for stale_line, goal_slot": it reads the learner copy (shipped with empty answers), not `solutions/chapters/07-equality/exercises/03-st-the-slot-left-behind/ANSWERS.toml`. The protected file gives each `answer` as a list of accepted strings, which the learner-file reader does not accept either (copying it over the learner file also reads as "no answer yet"). On a scratch copy, learner files with single strings grade as expected: `"rw [← h] at s"` / `"old"` and `"t1"` / `"s✝"` meet the goal; `"exact s.inRange"` / `"new"` fails and names `stale_line` and lesson 07-03.

## What the chapter does now

Nothing changes in the item. The AUDIT-LOG entry for 07-03 records the scratch-copy walk.

## Request

Under `--reference` (and `check --all`), grade an `ANSWERS.toml` item by checking that the protected file parses and that its first accepted answer for each table satisfies the comparison, so CI catches a broken answers file.

**Chapter integrator (2026-12-01).** The protected file now holds one string per question and no `lesson` (`stale_line = "rw [← h] at s"`, `goal_slot = "old"`), like the other chapter 07 answers items, so `./prove check 07-03-st --reference` meets the goal for the answers file. The list to restore is in `DECISIONS/open-07-gate-answers-reference.md`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved** with the canonical open-12-06-requests §1: under `--reference` (and `check --all`) the learner's `ANSWERS.toml`/`VERDICTS.toml` is written from the protected file (each first answer; each verdict with an evidence command of its first accepted subcommand on its target) and graded against it, so lists and `lesson` keys are no longer read as the learner's (selftest rows 220, 221).

**Chapter 07 fixer, 2026-12-01: resolved.** The protected answers of 07-03-st are the lists of `open-07-gate-answers-reference.md` with `lesson = "07-03"`; `./prove check 07-03-st --reference` meets the goal for both files.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (answers under `--reference`). No engine item open.
