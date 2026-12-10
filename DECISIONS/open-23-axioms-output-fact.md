<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23 No generated form renders a `./prove axioms` line

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking. Recorded 2026-12-02 by the chapter 23 fixer (round 1). Owner: engine owner (`./prove dev facts`) and site owner (a substitution or directive).

## Evidence

Lesson 23-03's LAB asks the learner to run `./prove axioms` on two demos and read the result. A round-1 reviewer found the verdict "outside this file's allow-list", and the `def` lines the command prints, unexplained; to an engineer it looks like a failure. The fix asked for quoting one generated line in full. On the pin, `./prove axioms chapters/23-bits/demos/BvDecideFootprint.lean` prints one `def` line and one `theorem` line whose shape is `theorem <name>: axioms: <list> (outside this file's allow-list (<allow-list>): <names>)`. No generated file holds that text: `generated/out/23-bits/demos/BvDecideFootprint.txt` is the `./prove check` output ("as expected: axioms …"), `{{fact … axioms}}` gives the list only, and the native axiom's name is version-scoped (`…ax_1` in the worker, `…ax_1_5` in the editor), so `#guard_msgs` cannot pin it either. The prose lint refuses a hand-typed axiom line.

## What the chapter does now

23-03's LAB describes the two parts of a theorem line in words (the footprint after `axioms:`, then the bracketed verdict against the course's default allow-list), says that `def` lines are listed too and can be skipped, and says that an entry outside the list is expected for these demos. The list itself is quoted only through `{{fact 23-bits/demos/BvDecideFootprint axioms}}`, in commit b's reveal.

## Request

Write `./prove axioms <file>` output for demos into `generated/out/<key>.axioms.txt` during `./prove dev facts` (normalised like the other outputs), and let a lesson render it with `{{output <key>.axioms}}` or `:::expected <key> axioms`. Restore: replace the LAB's description with the generated line and keep one sentence on each part.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: `./prove dev facts` writes `generated/out/<key>.axioms.txt` (the `./prove axioms` lines) for every demo, quotable with `:::expected <key>.axioms` or `{{output <key>.axioms}}`. Applied in 23-03's LAB: `:::expected 23-bits/demos/BvDecideFootprint.axioms` replaces the description of the line.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (`generated/out/<key>.axioms.txt`). No engine item open.
