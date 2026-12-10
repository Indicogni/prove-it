<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Open: lesson 31-01 requests

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (not blocking). Filed by the 31-01 lesson builder, 2026-12-02.

## 1. Commit b's `low` band and M67

**Evidence.** The 31-01 brief asked for `misc=M67` on the `low` band of commit b (`#eval mid 8 3`). `node site/build.mjs` refuses it: "misc=M67 is tested here, but site/misconceptions/M67.json has no placement for 31-01". `site/misconceptions/` and `chapter.json` belong to the integrator and the chapter lead.

**What the chapter does now.** The `low` band names `misc=M51` and its feedback talks about letting the whole formula collapse at 0 (if you said 0) and expecting the probe to stay inside the range (if you said 3).

**Request.** If the lead wants M67 recorded for this band, add `{ "lesson": "31-01", "note": "revisit" }` to `site/misconceptions/M67.json` and to the 31-01 `misconceptions` in `chapter.json`; the builder then switches the band back. Otherwise close as is.

## 2. Generated files left to the integrator

**Evidence.** `./prove dev gen --check` reports `STALE: math/chapters/31-numbers-and-casts/PREDICT.md` and `math/solutions/chapters/31-numbers-and-casts/PREDICT-ANSWERS.md`. They are chapter-wide files generated from every lesson's commits, and four other builders are writing lessons of chapter 31 at the same time.

**Request.** Regenerate them (`./prove dev gen`) once all five lessons are in.

## 3. GAP marker left in a warm-up

**Evidence.** On a scratch copy, `31-01-ex1` with every GAP filled and one `-- GAP` marker left on a working answer prints "starter state not as expected: expected sorry, got pass", not "g2 still has its GAP marker". `31-01-ex2` with a marker left prints "starter state: as shipped, as expected (sorry)" because its unchosen slots keep their `sorry`. This is the engine behaviour already recorded in `DECISIONS/open-32-show-kind.md`; nothing in 31-01 depends on it.

## Integrator resolution, 2026-12-02

§1 closed as is: CURRICULUM.md places M9 and M51 in 31-01 and not M67, so commit b keeps `misc=M51`. §2 resolved: `./prove dev gen --check` reports nothing stale for chapter 31 (PREDICT files current). §3 stays with `DECISIONS/open-32-show-kind.md` (engine).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- The marker case is done (open-21-02-one-line-marker). No engine item open.
