<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 A number commit whose answer is exact counts "close" as right

Status: resolved 2026-12-01 by the site owner (`exact: true`). Before: open question (site owner). Not blocking. Recorded 2026-12-01 by the chapter 01 fixer (round 2).

## Evidence

`site/assets/course.js`, `bandFor` and the commit handler: a guess within 10 % of the answer falls in the `close` band, and `right = rec.band === 'exact' || rec.band === 'close'`. Lesson 01-01's commit a asks for the value of `#eval 2 + 3 * 4`, whose answer is 14: a guess of 13 or 15 is recorded as right, although precedence gives one exact value and the calibration display then credits a wrong prediction. `site/lib/lint.mjs` requires every number commit to have a `close` band (`number commit needs a "close" band with feedback`), so the chapter cannot drop the band. The same holds for every goal-count commit in chapters 00 and 04, whose `close` feedback already says "Goal counts are exact".

## What the chapter does now

01-01 commit a keeps a `close` band, with feedback that says the guess is not right ("Not right, though near it. Precedence gives the line exactly one value…") and a misconception tag (`misreads-the-tree`). Its `low` and `high` bands use the same tag, and its `other` band, where 20 lands, keeps `reads-left-to-right`.

## Request

Let a number commit declare that its answer is exact (for example `exact: true`, or by default when the answer is a Lean value), and then treat `close` as wrong in `course.js` and drop the lint's requirement for a `close` band.

**Site owner, 2026-12-01: resolved.** A number commit may say `exact: true`: only the exact answer is right, a `close` guess is shown as "Close, but not exact." and counted wrong, the band is labelled "Within 10 %, but not exact" and must name a tag, and the lint no longer requires a `close` band. 01-01 commit a can add `exact: true` and drop its `close` band.

## Chapter restore (2026-12-01, chapter 01 fixer, round 3)

01-01 commit a declares `exact: true` and has no `close` band. A guess of 13 or 15 now falls to `other`, whose feedback starts "Precedence gives the line exactly one value, so a near guess is still wrong", then the 20 (left-to-right) case. `node site/build.mjs` reports nothing for 01-01.
