<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01-03 The construct `f(x, y)` cannot be written in lesson front matter, and 01-03 schedules seven constructs

Status: resolved 2026-12-01 (integrator: row; chapter 01 fixer round 3: restore verified, "Chapter restore", below). Before: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open. Blocking for 01-03's "lint: 0 errors" (§16.2). Owner: site (`site/lib/md.mjs` `parseFrontMatter`) and engine (the front-matter reader behind `./prove dev gen`), or the integrator (the token's spelling and the 01-03 row of `generated/schedule.constructs.json` with `chapter.json`). Same cause as `DECISIONS/open-02-01-front-matter-constructs.md` (braces and commas) and `open-02-02-front-matter-constructs.md`. Recorded 2026-12-01 by the 01-03 lesson builder.

## Evidence

`chapters/01-values-types-functions/chapter.json` (and `generated/schedule.constructs.json`) schedule 01-03's constructs as `[def, fun x => …, →, f x y, f(x, y), if … then … else, (· + 1)]`. Written exactly so in `lessons/03-functions-and-arrows.md`, `node site/build.mjs` reports:

```text
error    chapters/01-values-types-functions/lessons/03-functions-and-arrows.md:1  at most six new constructs per lesson, library constants aside (found 8, §3.7)
error    chapters/01-values-types-functions/lessons/03-functions-and-arrows.md:1  constructs [def, fun x => …, →, f x y, f(x, y), if … then … else, (· + 1)] differs from the schedule in chapter.json [def, fun x => …, →, f x y, f(x, y), if … then … else, (· + 1)] (§4.3)
```

and `./prove dev gen --check` prints "`constructs` differs from chapter.json" for the lesson. The flow-list parser splits items on every `,`, so `f(x, y)` becomes the two items `f(x` and `y)`: eight items, and a list that no longer equals the schedule. No spelling of `f(x, y)` passes.

Two problems, not one:

1. **The comma.** As in 02-01 and 03-02.
2. **The cap.** Even parsed correctly, the schedule lists seven constructs for 01-03, one over the cap of six (§3.7 rule 1). `f(x, y)` is not a construct the learner writes; it is the misconception M86 that the lesson confronts (`demos/TupleCall.lean`, `demos/NoSpaceCall.lean`). `f x y` (application) is the construct.

## What the lesson does now

The front matter copies the schedule exactly, as the chapter 01 lead asked ("do not change introduces/constructs"), so both errors stay in the build. The lesson teaches every listed construct, and teaches `f(x, y)` as the call that does not work.

## Request

Preferred: drop `f(x, y)` from the 01-03 row of the construct schedule and `chapter.json` (it names a misconception, not syntax; M86 already records it), which fixes both errors at once. Otherwise, accept double-quoted flow-list items containing `,` in both front-matter parsers (the request of `open-02-01-front-matter-constructs.md`) and raise or waive the cap for 01-03.

**Restore when resolved:** set the front matter `constructs` line to the new schedule row, rerun `node site/build.mjs` and `./prove dev gen --check`, and record the verdict lines in `AUDIT-LOG/01.md`.

## Fixer round 1 (2026-12-01)

The fixer tried the respellings: `"f(x, y)"` in 01-03 and `"{α}"` in 01-04. `node site/build.mjs` then reported, for 01-03, "constructs [def, fun x => …, →, f x y, "f(x, y)", if … then … else, (· + 1)] differs from the schedule" (the site splits on the comma inside the quotes), and for 01-04, "flow list for "constructs" may hold only scalars" and "missing front-matter key "constructs"" (the site refuses braces even inside quotes). Both lessons are back to the spelling above. The request stands; no chapter-side spelling passes both readers.

## Integrator resolution (2026-12-01)

**Resolved by the preferred fix.** `f(x, y)` (misconception M86, not syntax) is gone from the 01-03 row, `chapter.json` and the front matter; the row's text says `f(x, y)` is M86. 01-03 now lists six counted constructs (`def`, `fun x => …`, `→`, `f x y`, `if … then … else`, `(· + 1)`). The registry entry `no-tuple-call` stays registered and unscheduled ("waiting for a schedule row" in `./prove dev constructs`), which changes nothing for the policy. Rows land in `generated/schedule.constructs.json`, the lesson's `constructs` in `chapter.json` and the lesson's front matter in one change; `./prove dev constructs` regenerated `generated/constructs.core.json`, and `node scripts/ci/split-check.mjs` reports "all data files agree". The engine owner added the registry entries for the new constants and kinds in the same round.

## Chapter restore (2026-12-01, chapter 01 fixer, round 3)

**Resolved.** The 01-03 front matter `constructs` line equals the integrator's row in `chapter.json` and `generated/schedule.constructs.json`: `[def, fun x => …, →, f x y, if … then … else, (· + 1)]` (the integrator wrote it in the same change; the fixer checked it item by item). Verified after the change:

- `node site/build.mjs`: no error or warning for any chapter 01 lesson (no cap or mismatch line for 01-03).
- `./prove dev gen --check`: no problem line for chapter 01 (the remaining lines are other chapters' `CONCEPTS.md` quotes, from concurrent `dev facts` runs).
- `node scripts/ci/split-check.mjs`: "all data files agree".

Recorded in `AUDIT-LOG/01.md` (fixer round 3); the restore row there is struck.
