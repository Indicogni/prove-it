<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03 Learner `NOTES.md` files are not gitignored

Status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open (integrator; `.gitignore` is a global file). Recorded 2026-12-01 by the chapter 03 fixer (round 1). Not blocking. Re-escalated in round 2 (below).

## Evidence

`./prove notes 03` writes `chapters/03-statements-are-types/NOTES.md`, a tracked chapter folder. The repository `.gitignore` lists `NOTES.md.bak*` but not `NOTES.md` (checked on 2026-12-01), so a learner's notes show up in `git status` and can be committed to a public fork by accident. Chapter 03 sends learners to `NOTES.md` from every EXPLAIN IT, the gate and twin predictions, the review comment and the AI item's verdict.

## What the chapter does now

03-01's EXPLAIN IT, the first place the chapter sends the learner to `./prove notes`, adds: "`NOTES.md` is yours; keep it out of commits to a public fork."

## Request

Add `chapters/*/NOTES.md` and `math/chapters/*/NOTES.md` to `.gitignore`. When it lands, 03-01 can drop the sentence.

## Re-escalation, 2026-12-01 (chapter 03 fixer, round 2)

Still open: `.gitignore` lists only `NOTES.md.bak*`. Reviewers confirmed that the gate prediction (gate and twin READMEs) and the review comment (`review/REVIEW.md`) go into the tracked `NOTES.md` with no warning. The chapter now repeats the one-line warning ("`NOTES.md` is yours; keep it out of commits to a public fork") in `gate/README.md`, `gate/twin/README.md` and `review/REVIEW.md`, besides 03-01's EXPLAIN IT. **Request (integrator):** add `chapters/*/NOTES.md` and `math/chapters/*/NOTES.md` to `.gitignore` (not chapter-owned); when it lands, the four sentences can go.

## Integrator resolution (2026-12-01)

**Resolved.** `.gitignore` lists `chapters/*/NOTES.md` and `math/chapters/*/NOTES.md` (`git check-ignore -v chapters/03-statements-are-types/NOTES.md` names the line). Chapter 03 may drop its four warning sentences.
