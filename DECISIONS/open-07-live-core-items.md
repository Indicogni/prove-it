<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07 Browser links for Core-track exercises

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (CLI owner). Recorded 2026-12-01 by the chapter 07 round-2 fixer. Not blocking.

## Evidence

`./prove dev gen` writes `generated/live.json` with the browser version of every **Essentials** Warm-up and Core exercise (`tools/ARCHITECTURE.md`, "Live links"). Its chapter 07 keys are the items of 07-01, 07-02 and 07-05 only. Lessons 07-03 and 07-04 are Core-track lessons, so `{{live 07-equality/exercises/03-ex1-rewrite-a-hypothesis/RewriteAHypothesis}}` and the other five would not resolve, and their PRACTICE sections carry no "In the browser" link. A learner on the software, math or mastery paths reads these lessons and gets no browser version.

## What the chapter does now

No `{{live}}` macro in 07-03 and 07-04. The other three lessons keep theirs.

## Request

Generate live entries for Core-track Warm-up and Core exercises too: in chapter 07, `07-03-ex1`, `07-03-ex2`, `07-03-ex2m`, `07-04-ex1`, `07-04-ex2`, `07-04-ex2m`. When they exist, the chapter adds "In the browser: {{live …}}" to each PRACTICE line, as in 07-02.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** `./prove dev gen` writes `generated/live.json` entries for the Warm-up and Core exercises of every lesson on the Essentials, Software or Mathematics path in the core package, so 07-03 and 07-04 items get theirs.
