<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-drills Site requests for the drills (site owner)

Status: resolved 2026-12-09 ("§2 The grader line for reps"; the reps grade today (`./prove check rep-01`) and `site/site.json` lists no pending grader). Recorded 2026-12-09 by the drills builder (CURRICULUM §4.

**2026-12-09, drills master fixer:** §1 applied in `site/build.mjs` (`buildDrills` reads `math/drills/reps/` and `math/drills/mastery/D<n>/` too; `readmeOrder` finds a part written with its full path) and `site/lib/sets.mjs` (`partsMinutes` treats `math/drills/mastery/D1/math` as an alternative to `drills/mastery/D1/software`, with a test in `site/test/mastery.test.mjs`). §2 is moot: the engine grades `rep-NN` (engine requests §1). The short URLs of §1 (`/x/D1-math`, `/x/rep-13`) stay open: `./prove dev gen` writes `x/<ID>` for chapter items only.

## §1 The math package's drills are not on the page

**Evidence.** `node site/build.mjs` builds `/learn/prove-it/drills/` with "lint: 0 errors". `buildDrills` reads `drills/reps/` and `drills/mastery/D<n>/` at the repository root only, so the page lists fifteen reps and, under each mastery drill, the software variant and its twin. The three math reps (`math/drills/reps/13-finset-sums/`, `14-casts/`, `15-epsilon-n/`) and the math variants (`math/drills/mastery/D1/math/`, `D2/math/`, with their `twin/` folders) are missing, and the page's time ("about 6 h 30 min: 2 h 30 min of reps, 4 h for 2 mastery drills") leaves out the math reps.

**Why they live there.** They import Mathlib, and a core-package file never does (AUTHORING §6, §12 rule 5); the layout follows the math-lens items of core chapters, the same relative path under `math/` (`open-45-05-math-item-lookup.md`).

**Request.** In `buildDrills`, read the parts of `math/drills/reps/` and of `math/drills/mastery/D<n>/` too, merging each `D<n>` with the root folder of the same name (`partsMinutes` already treats `software/` and `math/` as alternatives, so the drill's time stays 2 h). Short URLs `/x/D1-math`, `/x/D1-math-twin`, `/x/rep-13` as for the others.

## §2 The grader line for reps

**Evidence.** Each rep README ends with "Done when: `./prove check rep-NN` prints …", which the engine cannot run until `open-drills-engine-requests.md` §1 lands. The mastery drills' grader line, `./prove check --drill N [--twin]`, runs today for the software variants.

**Request.** Until §1 of the engine requests lands, show the reps' grader as pending (`site/site.json` `graders_pending`, the mechanism the capstones used), or say on the page that the rep commands land with the engine.
