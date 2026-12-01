<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02-02 The construct token `[a, b]` cannot be written in lesson front matter

Status: open. Blocking for 02-02's "lint: 0 errors" (§16.2). Same cause and same request as `open-02-01-front-matter-constructs.md` (owners: site `parseFrontMatter`, the engine's front-matter reader, or the integrator's spelling of the token). Recorded 2026-12-01 by the 02-02 lesson builder.

## Evidence

`chapter.json` schedules 02-02's constructs as `[inductive, Option, List, [a, b], ::, ++, mutual, :::deeper]`. Written exactly so in `lessons/02-inductive-types-are-trees.md`, `node site/build.mjs` reports:

```text
error    chapters/02-data-you-define/lessons/02-inductive-types-are-trees.md:12  flow list for "constructs" may hold only scalars
error    chapters/02-data-you-define/lessons/02-inductive-types-are-trees.md:1  missing front-matter key "constructs"
```

and `./prove dev gen --check` prints "front matter does not parse" for the lesson. The token holds both brackets and a comma, so no spelling passes either parser.

## What the lesson does now

The front matter lists `constructs: [inductive, Option, List, ::, ++, mutual, :::deeper]`, without `[a, b]`, so it parses and `dev gen` reads its commits. The build and `dev gen --check` each report one remaining error, "`constructs` differs from chapter.json". REASON teaches the list literal `[1, 2, 3]` as planned.

**Restore when resolved:** put `[a, b]` back as the fourth item, `constructs: [inductive, Option, List, [a, b], ::, ++, mutual, :::deeper]` (with the quoting the fix chooses).

## Request

As in `open-02-01-front-matter-constructs.md`: accept double-quoted flow-list items containing `,`, `[`, `]`, `{` or `}` in both parsers, or respell the schedule token (for example `list literal`) in `chapter.json`, the schedule data and the registry row (`list-lit` in `open-02-registry.md`) together.

## A second finding: the schedule row is over the construct budget

With the front matter above, `node site/build.mjs` also reports "at most six new constructs per lesson, library constants aside (found 7, §3.7)". The lint counts as library constants only dotted names (`isLibraryConstant` in `site/lib/lint.mjs`), so `Option` and `List` count, and the full schedule row counts 8 (`inductive`, `Option`, `List`, `[a, b]`, `::`, `++`, `mutual`, `:::deeper`). `:::deeper` is a page directive, not Lean syntax, and `mutual` appears only inside the lesson's `:::deeper` fold. **Request (integrator):** drop `:::deeper` from 02-02's schedule row (it reads as a note that `mutual` is deeper-only), and either mark `Option` and `List` as library constants (types) in the lint or keep them out of the count. The lesson changes nothing until the schedule changes; `split-check` ties the front matter to it.
