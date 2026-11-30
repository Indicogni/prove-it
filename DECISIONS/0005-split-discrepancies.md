<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0005 Differences between the curriculum prose and the data tables at the split

Status: open question (integrator). Recorded 2026-11-29 during the Phase 0 split (§16.1 step 1).

## What happened

The split turned the binding tables of the full design (§4.3 schedules, §4.9 misconceptions, §4.10 figures) into data files. The chapter prose that moved to `CURRICULUM.md` also names misconceptions and figures, per chapter ("Misconceptions:", "Figures:") and inside lesson descriptions. The two sources disagree in the places listed below.

**Rule applied:** the tables are binding (§4.9 "placement is binding", §4.10 "binding"), so the data files follow the tables exactly and the prose was not changed. Lints read only the data files. Each chapter builder resolves the rows for their chapter: either add the placement to the data (a misconception or figure placement proposal in their `chapter.json`, promoted by the integrator into `site/misconceptions/` or `figures/figures.json`) or drop the mention from the prose.

## Chapter summary lines that name an item the table does not place in that chapter

| Chapter | Prose names | Table says |
|---|---|---|
| 09 | M1 (preview) | M1 placed in 00-04, 12-01, 33-01, 45-02 only |
| 46 | M56 (revisit), M69 (revisit) | M56 and M69 have no chapter-46 placement |

## Table placements the chapter summary line omits

| Chapter | Item | Table placement |
|---|---|---|
| 02 | I153 | 02-05 |
| 05 | I7 | 05-04 |
| 12 | M67 | 12-03 |

## Lesson descriptions that mention an item the table does not place there

| Lesson | Prose mentions | Table |
|---|---|---|
| 05-04 | M25 (revisited) | M25 placed in 04-02 only |

## Table placements the lesson description does not mention

These are placements the tables make that the lesson's prose line does not name. They are usually revisits and need no action beyond the builder knowing them; listed so nobody is surprised.

| Lesson | Items |
|---|---|
| 01-00 | I5 |
| 01-05 | I1 |
| 02-04 | I43 |
| 02-05 | I153 |
| 04-04 | I11 |
| 05-01 | I9 |
| 05-03 | I21 |
| 05-04 | I7 |
| 06-01 | I9 |
| 08-01 | I9 |
| 08-03 | I21 |
| 12-03 | M67 |
| 23-05 | I26 |
| 24-05 | M79 |
| 25-03 | I87 |
| 25-05 | I86 |
| 32-01 | M19 |
| 33-01 | M1, M45 |
| 33-05 | I105 |
| 34-01 | M37, M56 |
| 34-05 | M45 |
| 35-01 | M9, M53 |
| 36-01 | M12 |
| 36-02 | M10, I34 |
| 40-05 | I76 |
| 41-04 | M93 |
| 45-01 | M13 |

## Mapping choices made by the split (not discrepancies, recorded for review)

- Placements that are not lessons are kept as typed entries: figure I38 and I39 on the `home` page; figure I47 in the chapter 08 Stretch (`{"chapter": "08", "item": "stretch"}`); misconception M84 in the CP1 paper item (`{"checkpoint": "CP1", "note": "paper item"}`).
- A figure's register row lives in the `figures/figures.json` of its first placement's chapter (I38, placed only on `home` and in 00-05, lives in chapter 00).
- The tactic schedule's cell for 08-06 ("`cases` and `induction` on a hypothesis of an indexed inductive family (two forms)") became two registry keys, `cases (indexed-family-hypothesis)` and `induction (indexed-family-hypothesis)`; 43-03's "tactics the learner defines with `macro`" became the key `macro-defined`; `native_decide` and `decide (+native)` are recorded as `readonly_only`, not as introductions.
- The construct row of 09-03 says `termination_by` and `decreasing_by` are introduced at 33-02 on math-express; that is recorded as `also_introduced_in` on the 09-03 row and in 33-02's `constructs`.
- Suggested lesson slugs are the kebab-case of the title, ASCII, at most six words (§7.1), with symbols spelled out (`∀` as `forall`, `ℝ` as `real`) and two overrides where kebab-casing dropped the meaning: 07-01 `why-n-plus-0-reduces`, 20-02 `beq-versus-eq-in-proofs`. Chapter builders may change a slug before the lesson is published; after that it is a URL.
- Requires: only 44-01 → 02-06 is stated in the curriculum as a `requires` entry; no other lesson has one yet.
