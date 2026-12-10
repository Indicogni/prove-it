<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-30: `simpa` and `grind` on math-express (registry rows, and the four-tactic cap at 31-03)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, for the owner (grind) and the engine owner (the registry row the fixer added). Recorded 2026-12-02 by the chapter 30 fixer, finding "math-express never teaches simpa or grind" (mathematician-math-branch). Not blocking.

## Evidence

- `site/paths.json` math-express takes 10-01 and 10-02 only, so `simpa` (10-05) and `grind` (10-03) were refused by the path intersection in every item from 30-05 on and at CP3-M ("tactics within the CP3-M policy"; `math/checkpoints/CP3M-after-33/README.md`, Rules).
- 31-03, where the finding asks for a `grind` preview in the map of territories, already introduces four tactics (`ring`, `linarith`, `norm_num`, `positivity`). A schedule row for `grind` at 31-03, even path-scoped, must appear in the lesson's `introduces` (`scripts/ci/split-check.mjs`, "scheduled but not in the lesson's introduces"), which would make five: AUTHORING §3.7 rule 1 caps a lesson at four, and on math-express all five would be new. A reading-only row has the same problem and would not let CP3-M allow `grind` either (§3.7 rule 5).
- `grind` on the lesson's goals (scratch, then `math/chapters/31-numbers-and-casts/demos/GrindPreview.lean`): it closes the square of a sum and the midpoint fact, and fails on `2 * a * b ≤ a ^ 2 + b ^ 2`.

## What the chapter does now

- `simpa`: a math-package schedule row introduces it at 30-05 on `math-express` and `mastery-math` (`generated/schedule.tactics.json`), with registry entry `simpa-math` in `tools/registry/tactics.math.json` and its demo region in `tools/registry/math/Tactics.lean` (the shape of `split-math`). 30-05 teaches it beside `simp?` (`demos/SimpaUsing.lean`). Every chapter 30 item from 30-05 on, and every item of chapters 31 to 33 that denied `simp` without `simpa`, now denies `simpa` explicitly. CP3-M allows it.
- `grind`: a `:::preview` in 31-03's map of territories, from the read-only demo above; no schedule row. It stays off the math-express policy, and so off CP3-M; the CP3-M texts say it is only previewed.

## Request

1. Engine owner: confirm the `simpa-math` registry row (a data edit in `tools/`, made by a chapter fixer because the finding is fixed at the root there), or move it.
2. Owner: choose one, if `grind` should be on CP3-M for every path:
   (a) a full introduction of `grind` on math-express at a lesson with room under the cap (30-02, 30-04, 31-01, 32-05 or 33-03 introduce none), with a teaching section there; or
   (b) count the cap per path, so that a path-scoped introduction of a tactic another path already met counts only on the path where it is new (31-03 would then introduce five on math-express, which still breaks the cap there); or
   (c) keep the preview only, as now.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 **confirmed** by the engine owner: the `simpa-math` entry (`tools/registry/tactics.math.json`, demo region in `tools/registry/math/Tactics.lean`) is the right place; `./prove dev tactics --check` is clean. §2 is the owner's.
