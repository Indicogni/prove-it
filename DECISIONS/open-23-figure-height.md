<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23 Tall figures are scaled down by the figure height cap

Status: resolved 2026-12-02 by the site owner (the cap is lifted for tall figures). Before: open, not blocking (every chapter 23 figure renders whole and stays legible). Recorded 2026-12-02 by the chapter 23 integrator. Owner: site owner (`site/assets/figures.css`).

## Evidence

`site/assets/figures.css` line 83: `.fig-art svg { display: block; width: 100%; height: auto; max-height: 34rem; }`. 34rem is 544 px, so a figure drawn on a 300-unit-wide `viewBox` (BUILDER-NOTES, "Figure craft") that is taller than about 490 units is shrunk to fit the height, at every page width. Measured in the built pages (`node site/build.mjs`, Chromium at 390 px, `getBoundingClientRect` of `main svg[role=img]`): every figure box is 332 × 544 px or smaller, and the drawing inside is scaled by `544 / viewBox height` when that is below `332 / 300`.

| Figure | viewBox height | Scale at 390 px | 11-unit text renders at |
|---|---|---|---|
| I83 (23-05) | 687 | 0.79 | about 8.7 px |
| I36 (23-03) | 604 | 0.90 | about 9.9 px |
| I26 (chapter 10, placed in 23-05) | 560 | 0.97 | about 10.7 px |
| I162 (23-00) | 496 | 1.10 | 12.1 px (no shrink) |

The same cap applies at 1280 px, where the figure column is wider than 544 px, so tall figures are the smallest figures on the page at desktop width too. Other chapters' figures taller than 600 units: I21 (02), I1101 and I58 (11), I147 (01), I7 (04), I65 (10).

BUILDER-NOTES says "Taller is fine; wider is not", which the cap contradicts for figures above about 490 units.

## What the chapter does now

Nothing: I83 and I36 stay as drawn. Both are readable at 390 px in light, dark and `data-theme="dark"` (screenshots checked by the chapter integrator), but I83's text is below the 11 px the figure craft notes aim for.

## Request

Either lift the cap for figures whose `viewBox` is 300 units wide (for example `max-height: none` when the aspect ratio is taller than 1:1.6, or a `fig-tall` class the inliner sets from the `viewBox`), or state the height limit in BUILDER-NOTES and `AUTHORING.md` §3.6 (about 490 units on a 300-unit width) so that builders draw within it. If the limit stays, chapter 23 will redraw I83 with less vertical space between its four rows (target height 490 units).

## Site owner, 2026-12-02 (branch round): resolution

A figure whose viewBox is taller than 1.6 times its width gets the `fig-tall` class (`site/lib/figgen.mjs` `tallClass`): no height cap, at most 22rem wide, so I83 and I36 render their 11-unit text at about 1.1 to 1.2 times. BUILDER-NOTES (figure craft) and AUTHORING §3.6 state the rule. I83 needs no redraw.
