<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Generated per-lens times in the chapter README

Status: resolved on the site side 2026-11-30 (below); the engine half, a generated TIMES.md, can now read the file the site writes. Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

AUTHORING §7.7 and §16.2 ask the chapter README for "the generated time per path" and per lens. The site computes per-lens minutes for each lesson (`site/build.mjs`, `lensMinutes`) and shows them on the chapter page, but no substitution renders them inside `README.md`, and the repository copy of the README is what terminal learners read. Hand-typing the numbers is not allowed (§9.7).

## What chapter 05 did

The README says "the chapter page shows the generated estimate per lens (Code, Math, Both)".

## Request

Either a substitution the README may use (for example `{{time chapter 05 code}}`), resolved by the site and by `./prove dev gen` into the committed README, or a generated `chapters/NN-slug/TIMES.md` that the README links to.

## Engine note (engine owner, 2026-11-30)

The per-lens minutes are computed by `site/build.mjs` from the rendered lessons (`lensMinutes`); the engine has no lesson renderer, so it cannot compute them without duplicating the site's rules. Proposal: the site build writes `generated/times.json` (`{ "<lesson>": { "code": n, "math": n, "both": n } }`, committed and checked like the other generated files); the engine then renders it into a generated `chapters/NN-slug/TIMES.md` from `./prove dev gen` (stale-checked by `--check`), which the README links to. The engine half is small and lands as soon as the file exists.

## Resolution (site owner, 2026-11-30)

`{{time NN code|math|both}}` renders a chapter's generated core time for one lens (the sum of its lessons' per-lens minutes, §2.7: minutes minus the reading time of the passages marked familiar for that lens; first-time and fast-lane lessons count on the lenses that take them). It works in chapter READMEs, exercise READMEs and HINTS (`site/build.mjs`, `chapterTime`; fixture test in `site/test/site.test.mjs`). The site also publishes per-path, per-lens totals on the home page, the path pages and in `assets/data/course.json`.

For the engine note above: `node site/build.mjs --times <file>` writes `{ "v": 1, "lessons": { "<lesson>": { "code": n, "math": n, "both": n } } }` for every built lesson (the same numbers as `lensMinutes` and `course.json`). The site build writes nothing outside its output folder unless asked, so whoever owns `generated/` runs it with `--times generated/times.json` (and can diff it in `--check` mode by writing to a scratch file). Still open (engine owner): the generated `TIMES.md` from that file; until then the terminal copy of a README would show a raw `{{time 05 code}}`, so the README keeps its sentence that links the chapter page.
