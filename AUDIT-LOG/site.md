<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit log: the site

One entry per reviewed site change (`site/`, and the chapter files a site finding touches), newest last (AUTHORING §12.13). Reviewers are named by role, never by name. The engine has `AUDIT-LOG/engine.md`; chapters have their own files.

## Entry format

```
### <change> · <date> · <commit>

- Reviewer role: builder agent | site owner | programmer reader | mathematician reader | student-level reader
- Scope: the files and commands reviewed
- [ ] Behaviour matches AUTHORING (cite the section)
- [ ] Every rule the change adds is a build lint or a test
- [ ] node site/build.mjs: 0 errors; npm test passes
- [ ] Every displayed number, goal and message still comes from generated/
- Notes:
```

## Entries

### Spine review: the 25 site findings · 2026-12-01 · not yet committed

- Reviewer role: builder agent (site fixer)
- Scope: `site/build.mjs`, `site/lib/{md,lint,figgen,quant}.mjs`, `site/assets/{course.js,course.css,pages.css,figures.css}`, `site/assets/labs/{runtime,quantifier-game,truth-table,plausible-proof,proof-theater,labs}.*`, `site/templates/layout.html`, `site/site.json`, `site/misconceptions/` (M1, M2, M3, M22, M28, M32, M45, M46, new M96), `site/test/{dist,dist-checks,fixes}.mjs` and the fixture; chapter files the findings name: recall front matter (01-06, 02-05, 02-06, 03-01, 03-02, 07-01, 08-01, 08-02, 08-03, 09-01), chapter.json misconception notes and local tags (00, 02, 03, 05, 07, 08, 09, 10, 11, 12), the lesson lines that test `stronger-is-harder` (08-04, 11-05), the 13 spine READMEs, figures I6, I6b, I9, I9b, I43, I54, I62, I63, I65, I66-3, I66b-3, I69, I149, I166, I168, I908, I1102 and the captions that describe them (03-02, 03-04, 05-01, 06-06, 08-01); `START.md`; `AUTHORING.md` §3.5. Findings and their state: `DECISIONS/open-site-fixer-requests.md`.
- [x] Behaviour matches AUTHORING: §3.5 grammar (circle only with SAFE; dotted for open or later items, recorded as a new row; `goal:` and "✓ closed" recorded); §10.1 short URLs for checkpoints, capstones and their parts; §10.2 strip; §10.5 labs (status line for screen readers, zero layout shift for deep links); §4.9 misconception placements; §2.6 and §3.4 hours, now with gates, checkpoints and capstone on the path page.
- [x] Every rule added is a lint or a test: recall items on every route (error); misconception placement for a tested M-ID (error); a local tag defined twice (error); SAFE circle without the word (figure error); README `[E]` marks and time line (error); unreachable close band (warning); slug ending in a function word (warning until the renames in §22 land). Tests: `site/test/fixes.test.mjs` (closing advice, bands, placement lint, SAFE lint, course map), `site/test/dist.test.mjs` (no undefined/null/NaN/[object Object] in visible text, no duplicate ids, every URL shape `./prove url` prints resolves; headless-Chrome deep-link test with `PROVE_IT_BROWSER=1`, which passed on this machine: every chapter's last /x/ item lands between 0 and 120 px).
- [x] `node site/build.mjs`: 0 errors (the remaining warnings belong to chapters: unreachable close bands, slugs, prose budgets); `npm test`: all pass; `./prove dev gen --check`: up to date; `./prove check NN` for 00 to 12: 0 not met each.
- [x] Nothing hand-typed: the time budget, path neighbours, recall picks and glossary are generated from course data; no figure gained Lean text.
- Notes:
  - Checked in a browser (1280 px and 375 px): /x/05-04-ex1 and one item per chapter land at 88 px (72 px on set pages); the strip is one row of 53 px (was 105 px); on a phone the theme, lens and hint controls fold behind "Settings"; with the path saved as Essentials, 01-05's Next is 02-01 and 12-06's Next is the essentials capstone; with math-express on the Math lens, 03-01 recalls 00-01-a in place of 01-05-b; a right Quantifier Game prediction lost to a weak move now reads "Your prediction was right; this move was not", with no "null".
  - Concurrent work: other fixers edited `site/build.mjs`, `site/lib/lint.mjs` and chapter files during this pass; every edit here was an exact replacement on the current file, and the builds above ran into a private output folder.
  - Open: the engine's `./prove url essentials` and `dev facts --env` (§12, §13), slug renames (§22), a search index (§24), and the owner's ruling on the math-express budget (`DECISIONS/open-site-math-express-budget.md`).

### Recall lint reads every route variant · 2026-12-09 · not yet committed

- [x] `site/build.mjs` RECALL: the "recall item on every route" check iterated `pathData()`, which holds each path's first variant only, so a card from a lesson that mastery-math through math-express skips (42-05's 11-04-b) passed. It now iterates `ROUTES` (every variant, closure and fast lane), with the `soft` rule of the back-reference lint: a miss only on a soft route warns. New warnings: 09-06 (09-02-a, 09-05-a) and 11-06 (11-05-a) on the math-express route, recorded in `DECISIONS/open-site-variant-routes.md`. The per-lane `data-pick` map still keys on each path's first variant (unchanged).
- [x] `node site/build.mjs`: the one error is 43-05's hand-typed number (another fixer's file, edited during this pass); `npm test` 93 pass, 4 fail (the dist/build tests that need exit 0). Details in AUDIT-LOG/42.md, fixer round 3.
