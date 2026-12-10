<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site: the math-express time budget misses the MA pilot targets (owner question)

Status: open: "Question for the owner", owner, no ruling recorded yet. Recorded 2026-12-01 by the site fixer (spine review, finding "MA pilot targets").

## Evidence

AUTHORING §2.6 sets two pilot targets for the MA persona:

- time to a proof they rate "real mathematics" (06-05 or 07-05): at most 10 h on the fast lane;
- time from 00-01 to 30-01 on math-express, Math lens: at most 34 h.

The generated Math-lens minutes of the written lessons (§2.7: `minutes` less the reading time of passages marked `:::familiar math`), summed along each Math-lens route, give these cumulative hours (site build of 2026-12-01; `lensMinutes.math` in `assets/data/course.json`):

| Route (Math lens) | to 04-04 | to 05-02 | to 06-05 | to 07-05 | to 12-06 |
|---|---|---|---|---|---|
| math-express | 10.0 h | 12.6 h | 18.1 h | 22.1 h | 30.8 h |
| essentials (fast lane) | 9.5 h | 12.0 h | 16.9 h | 19.6 h | 30.2 h |
| math (fast lane) | 10.7 h | 13.3 h | 18.7 h | 22.8 h | 40.9 h |

To 12-06, math-express also takes nine chapter gates (about 6 h by their front matter) and CP1 (about 1 h 51 min by its parts, twins excluded). The path page now shows that whole budget per lens: for math-express, Math lens, about 38 h 40 min of written work before chapter 30 begins, against the 34 h target to 30-01. These are estimates, not measurements; the pilots (§16) decide.

## What the site does now

- The path page (`/paths/<name>/`) shows a "Time budget, per lens" table: lessons, gates, checkpoints and capstone, and their total, each a sum of the written parts' own estimates, so the stated hours include the gates and CP1.
- Nothing is trimmed from math-express: `site/paths.json` is unchanged.

## Remedies AUTHORING lists, and their state

1. **A graded math item a mathematician rates "real mathematics" by 04-04 or 05-02** (target 1). Owned by the chapter 04 fixer through the "one fact per lesson" item; not a site change.
2. **Trim the math-express spine list** (target 2). Candidates: 02-05 as a reference card on this lane (40 min on the Math lens), and 10-02's `Decidable` internals as a fold (part of its 37 min). Either needs the owner: 02-05 introduces classes and instances that later lessons on the lane name, and the route-aware back-reference lint would need each such reference qualified.
3. **Widen the "familiar if you write proofs" skim markers** in 01-06, 02-05 and chapters 03 to 07 (both targets). A chapter change, inside the 40 % cap.
4. **Show gates and CP1 in the time budget** so the stated hours are honest: applied (above).

## Question for the owner

Which of these should apply before the MA pilot: trim math-express (which lessons), raise the target, or wait for pilot medians? The site can show any change to `site/paths.json` the same day.
