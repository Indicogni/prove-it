<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Generated per-lens times in the chapter README

Status: open question (site owner and engine owner). Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

AUTHORING §7.7 and §16.2 ask the chapter README for "the generated time per path" and per lens. The site computes per-lens minutes for each lesson (`site/build.mjs`, `lensMinutes`) and shows them on the chapter page, but no substitution renders them inside `README.md`, and the repository copy of the README is what terminal learners read. Hand-typing the numbers is not allowed (§9.7).

## What chapter 05 did

The README says "the chapter page shows the generated estimate per lens (Code, Math, Both)".

## Request

Either a substitution the README may use (for example `{{time chapter 05 code}}`), resolved by the site and by `./prove dev gen` into the committed README, or a generated `chapters/NN-slug/TIMES.md` that the README links to.
