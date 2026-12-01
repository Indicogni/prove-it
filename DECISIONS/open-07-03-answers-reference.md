<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07-03 `--reference` does not grade a read-the-state item's ANSWERS.toml

Status: open question (engine owner). Recorded 2026-12-01 by the 07-03 lesson builder. Not blocking: the answers were checked by a learner walk on a scratch copy.

## Evidence

`./prove check 07-03-st --reference` grades the protected `SlotLeftBehind.lean` ("goal met: pass") but reports the item's `ANSWERS.toml` as "starter state: no answer yet; write one for stale_line, goal_slot": it reads the learner copy (shipped with empty answers), not `solutions/chapters/07-equality/exercises/03-st-the-slot-left-behind/ANSWERS.toml`. The protected file gives each `answer` as a list of accepted strings, which the learner-file reader does not accept either (copying it over the learner file also reads as "no answer yet"). On a scratch copy, learner files with single strings grade as expected: `"rw [← h] at s"` / `"old"` and `"t1"` / `"s✝"` meet the goal; `"exact s.inRange"` / `"new"` fails and names `stale_line` and lesson 07-03.

## What the chapter does now

Nothing changes in the item. The AUDIT-LOG entry for 07-03 records the scratch-copy walk.

## Request

Under `--reference` (and `check --all`), grade an `ANSWERS.toml` item by checking that the protected file parses and that its first accepted answer for each table satisfies the comparison, so CI catches a broken answers file.

**Chapter integrator (2026-12-01).** The protected file now holds one string per question and no `lesson` (`stale_line = "rw [← h] at s"`, `goal_slot = "old"`), like the other chapter 07 answers items, so `./prove check 07-03-st --reference` meets the goal for the answers file. The list to restore is in `DECISIONS/open-07-gate-answers-reference.md`.
