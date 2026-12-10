<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site-fixer: the spine review's site findings, and what is left for others

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: site findings applied 2026-12-01 by the site fixer (spine review); the requests below (§12 engine, §13 engine, §22 integrator, §24 later) are open. Code comments cite these sections as "open-site-fixer §N". The audit entry is `AUDIT-LOG/site.md`.

| § | Finding | State |
|---|---|---|
| 1 | Previous/Next follow course order, not the learner's path | applied: per path and lens neighbours (checkpoints and capstones included) in `nav.pn[data-pn]`, swapped by `course.js`; "Not on your path" on off-route targets; the last written lesson lists each path's next step |
| 2 | math-express misses the MA pilot targets | owner question in `open-site-math-express-budget.md`; the path page shows gates, checkpoints and capstone in its time budget |
| 3 | fast-lane routes recall cards the reader never took | applied: lane substitutes in ten lessons; the page picks the card each route took; a build check; `open-02-requests` §11 marked applied |
| 4 | the SAFE circle used without the word SAFE | applied: I43 (dot), I62, I908, I65, I66-3, I66b-3 (✓), I166 (SAFE added); figure lint |
| 5 | dashed lines carry three meanings | applied: `fig-open` (dotted, muted) for open or later items in I6, I6b, I9, I9b, I54, I63, I149, I168, I908, I1102; §3.5 row; captions updated |
| 6 | goal-card forms and closed marks vary; I9 and I9b legends differ | applied: §3.5 records `goal:`, "✓ closed", and the I9/I9b legend; I66-3, I66b-3, I69 aligned |
| 7 | distractors test M-IDs their placements do not list | applied: placements for twelve pairs, chapter.json notes, lint |
| 8 | README Essentials marks and time lines differ | applied: "[E]" after the ID in every spine README; one `{{time NN lens}}` sentence; lint against `site/paths.json` |
| 9 | branch and Mastery chapters print "Part undefined" | applied: grouped by branch; unwritten groups fold into "Coming next" |
| 10 | Quantifier Game prints "null" and blames a right prediction | applied, with unit tests |
| 11 | deep links land far past their target | applied: no smooth scroll on the first jump; the target is held in view while labs mount; scroll compensation where the browser has no scroll anchoring; browser test |
| 12 | `./prove url` shapes that 404 | site applied: `/CP1`, `/x/CP1-<part>`, `/x/capstone-<name>[-<part>]`, `/essentials`, `/x/essentials-<part>`. **Engine request:** `./prove url essentials` still stops with "usage: no page for essentials"; let `shortUrlOf` accept a capstone name (and `essentials-<part>`) and print `/x/capstone-<name>`, which the site now resolves |
| 13 | the setup page says the engine is under construction | applied: build-phase passages in `START.md` sit between `<!-- build-phase -->` markers and show only while `site.json` `release_state` is "build"; the cards link to the guide's sections; `.lbl` no longer stretches. **Engine request:** `./prove dev facts --env` is still `notImplemented`, so `generated/env.json` does not exist and the sizes in "What it takes" remain the design-time figures; when it lands, the site should print them as facts |
| 14 | duplicate ids on the reference page; "undefined" placement | applied: `?` slugs as `-q`; stronger-is-harder is M96, tested by M-ID in 08-04 and 11-05; a tag defined twice is an error; checkpoint placements render as "CP1 (paper item)" |
| 15 | Plausible Proof line labels read glyphs twice | applied |
| 16 | number commits show unreachable bands | applied: unreachable bands are left out; the hit band shows beside the exact one; the rest behind "Other answers"; lint warning (nine close bands in chapters can be removed by their owners) |
| 17 | visible lab status, stale no-JS note, early "Play again", silent Truth Table | applied |
| 18 | the sticky bar is tall and the header crowds a phone | applied: one row, truncated path, one "So far" menu, "Jump to the lab", a Settings disclosure on phones |
| 19 | Goal Tree labels are small and cut | applied: 13 px text, cards sized to the goal up to 340 units then wrapped, the tree drawn at its own size, the panel fits its content |
| 20 | Proof Theater shows an effect before its cause; repeated "SOURCE" | applied: a same-line inner step folds into its outer step; one label; the source pane wraps and widens on desktop |
| 21 | input sequences break mid-token | applied |
| 22 | slugs end mid-phrase | **Integrator request, open.** A lint warns on a slug that ends in a function word. Renaming files under chapter builders who are editing them is unsafe, so the renames wait for a quiet tree. Proposed slugs (old slug into `site/redirects.old.json` for each): 01-05 `a-test-is-a-theorem-about-one-input`, 03-04 `what-counts-as-a-proof`, 05-02 `disjunction-is-an-inductive-with-two-constructors`, 07-02 `rw-is-find-and-replace`, 07-03 `rw-at-and-the-dagger-it-leaves`, 09-06 `run-it-in-a-real-program`, 11-03 `find-the-lemma`, 11-04 `extract-a-lemma-top-down`; then make the lint an error |
| 23 | home page and Labs index | applied: unwritten groups collapse into "Coming next"; the course map wraps titles and links rows to the list; lab cards with a preview, three featured lessons and the full list in a fold |
| 24 | no glossary | applied: a generated Glossary section on the reference page (`/reference/glossary` lands on it). **Later:** a static search index (titles, headings, tactics, glossary), og:image and Course JSON-LD |
| 25 | the suite missed these defects | applied: `site/test/dist.test.mjs` (visible-text scan, duplicate ids, URL shapes) and an optional headless-Chrome deep-link test (`PROVE_IT_BROWSER=1`) |

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §12 **resolved 2026-12-08** (`Prove.shortUrlOf`): `./prove url essentials` prints `/x/capstone-essentials`, and `./prove url essentials-sort` (a capstone part) `/x/capstone-essentials-sort`; selftest row 294.
- §13 (`./prove dev facts --env`, `generated/env.json`): **deferred, later** (about 80 lines). Reason: the disk and memory facts must be measured on the CI runners and the dev containers (§9.6), not on a build machine; START keeps the design-time figures meanwhile.
