<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site Math-package items of core Mastery chapters

Status: open (chapter 40 and 41 owners). Not blocking: the build warns, it does not fail. Recorded 2026-12-09 by the site owner.

## Evidence

Chapters 40 to 43 and 45 keep their Mathlib items in the math package at the same path (`math/chapters/40-dependent-types/exercises/05-ex4m-sums-over-tuples/`, and `41-03-ex4m`, `42-04-ex4m`, `43-03-ex3m`, `45-05-ex2m`). The site read exercises from the core folder only, so these five never rendered: their lesson pages had no card for them, and `/x/45-05-ex2m`, which `./prove url` prints, had no page. `site/test/dist.test.mjs` ("every URL shape ./prove url prints resolves") began to fail on 2026-12-09, once `generated/short-urls.json` was regenerated with these ids.

## What the site does now

`site/build.mjs` reads a core chapter's `math/<chapter folder>/exercises/` as well, so the five render on their lessons and their short URLs land (an id in both folders fails the build). Two content gaps the site had never linted show up, and warn instead of failing the build:

- `chapters/40-dependent-types/HINTS.md` has no `### 40-05-ex4m hint 1` to `hint 4`, so the Stretch shows no hint ladder.
- `math/chapters/41-under-the-hood/exercises/03-ex4m-sums-of-classes/README.md` does not end with the `Done when: ./prove check … prints "…"` line, because the item is ungraded for now (`DECISIONS/open-41-03-ex4m-reference.md`).

## Request

1. Chapter 40: add the four hint levels for `40-05-ex4m`.
2. Chapter 41: add the `Done when` line once `open-41-03-ex4m-reference.md` is resolved.
3. Site owner, after both: make these two checks errors for math-package items too (`say` and `hintLadder(…, soft)` in `site/build.mjs`).
