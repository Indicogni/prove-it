<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02-01 A construct token with braces cannot be written in lesson front matter

Status: open. Blocking for 02-01's "lint: 0 errors" (§16.2). Owner: site (`site/lib/md.mjs` `parseFrontMatter`) and engine (the front-matter reader behind `./prove dev gen`), or the integrator (the token's spelling in `chapter.json`). Recorded 2026-12-01 by the 02-01 lesson builder.

## Evidence

`chapter.json` schedules 02-01's constructs as `[structure, { x := … }, ⟨…⟩, s.f, .1, .2, open]`. Written exactly so in `lessons/01-structures-and-counting-inhabitants.md`, `node site/build.mjs` reports:

```text
error    chapters/02-data-you-define/lessons/01-structures-and-counting-inhabitants.md:12  flow list for "constructs" may hold only scalars
error    chapters/02-data-you-define/lessons/01-structures-and-counting-inhabitants.md:1  missing front-matter key "constructs"
```

and `./prove dev gen --check` reports "front matter does not parse" for the lesson, so its commits are left out of `PREDICT.md`. The flow-list parser splits items on `,` and rejects any item containing `[`, `]`, `{` or `}`, quoted or not (`md.mjs`, the check after `inner.split(',')`). No spelling of `{ x := … }` passes. The same parser splits 03-02's `⟨hp, hq⟩` at its comma (`node site/build.mjs`: "constructs [→, ∧, ⟨hp, hq⟩, And, fun h => h] differs from the schedule").

## What the lesson does now

The front matter lists `constructs: [structure, ⟨…⟩, s.f, .1, .2, open]`, without `{ x := … }`, so it parses and `dev gen` reads the commits. The build and `dev gen --check` each report one remaining error, "`constructs` differs from chapter.json". The lesson teaches `{ x := … }` and `{ s with … }` in REASON as planned.

**Restore when resolved:** put `{ x := … }` back as the second item, `constructs: [structure, { x := … }, ⟨…⟩, s.f, .1, .2, open]`.

## Request

Either (preferred) accept double-quoted flow-list items that contain `,`, `[`, `]`, `{` or `}` in both front-matter parsers (site and engine), comparing the unquoted text with `chapter.json`; or have the integrator respell the schedule token without braces (for example `structure instance`) in `chapter.json`, the schedule data and the registry row together.
