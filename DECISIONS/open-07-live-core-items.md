<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07 Browser links for Core-track exercises

Status: open question (CLI owner). Recorded 2026-12-01 by the chapter 07 round-2 fixer. Not blocking.

## Evidence

`./prove dev gen` writes `generated/live.json` with the browser version of every **Essentials** Warm-up and Core exercise (`tools/ARCHITECTURE.md`, "Live links"). Its chapter 07 keys are the items of 07-01, 07-02 and 07-05 only. Lessons 07-03 and 07-04 are Core-track lessons, so `{{live 07-equality/exercises/03-ex1-rewrite-a-hypothesis/RewriteAHypothesis}}` and the other five would not resolve, and their PRACTICE sections carry no "In the browser" link. A learner on the software, math or mastery paths reads these lessons and gets no browser version.

## What the chapter does now

No `{{live}}` macro in 07-03 and 07-04. The other three lessons keep theirs.

## Request

Generate live entries for Core-track Warm-up and Core exercises too: in chapter 07, `07-03-ex1`, `07-03-ex2`, `07-03-ex2m`, `07-04-ex1`, `07-04-ex2`, `07-04-ex2m`. When they exist, the chapter adds "In the browser: {{live …}}" to each PRACTICE line, as in 07-02.
