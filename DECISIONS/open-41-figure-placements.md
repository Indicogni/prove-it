<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41 Figure placements owned by other chapters

Status: open (chapter 02, 12 and 32 owners, or the integrator). Not blocking for chapter 41's content; §1 makes `split-check` pass again. Recorded 2026-12-08 by the chapter 41 fixer (round 1).

## 1. I18 and I60 are replaced in chapter 41 by I18b and I60b

**Evidence.** Fixer round 1 drew `I18b` (the full tower with each floor's `Sort` number, `chapters/41-under-the-hood/figures/I18b-the-full-universe-tower.svg`) for 41-01 and `I60b` (the trust ladder with 12-05's rungs shaded and the three 41-05 rungs outlined, `…/I60b-the-trust-ladder-in-full.svg`) for 41-05, both registered in chapter 41's `figures.json`. 41-05 no longer needs the corrective sentence about I60's "planned" comparator rung (`open-41-05-i60-comparator.md`, now settled for chapter 41). `node scripts/ci/split-check.mjs` then reports:

```text
split-check: figure placement 41-01|I18 is in figures.json but missing from the lesson's chapter.json
split-check: figure placement 41-05|I60 is in figures.json but missing from the lesson's chapter.json
```

**Request.** Remove the `41-01` placement from I18 in `chapters/02-data-you-define/figures/figures.json` and the `41-05` placement from I60 in `chapters/12-honest-statements/figures/figures.json`. CURRICULUM's "I18 (full)" for 41-01 and "I60 revisited" for 41-05 are met by the variants.

## 2. I103 at phone width

**Evidence.** A chapter 41 reviewer found I103's crossing arrows hard to read at 390 px; the highlighted row is lost among them. 41-00 places I103 (owned by chapter 32).

**Request (chapter 32 owner).** Untangle the arrows of the highlighted row at phone width, or redraw them with fewer crossings. Chapter 41 does not edit I103.

## Integrator resolution (Mastery fixes, 2026-12-09)

§1 applied: I18 no longer places 41-01 and I60 no longer places 41-05; `split-check`: all data files agree. §2: see `open-41-00-requests.md` §5 (I103 redrawn).
