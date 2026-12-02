<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02-01 A construct token with braces cannot be written in lesson front matter

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); chapter restore confirmed 2026-12-01 by the chapter 02 fixer, round 3 ("Chapter applied", below): **resolved**. Was blocking for 02-01's "lint: 0 errors" (§16.2). Owner: site (`site/lib/md.mjs` `parseFrontMatter`) and engine (the front-matter reader behind `./prove dev gen`), or the integrator (the token's spelling in `chapter.json`). Recorded 2026-12-01 by the 02-01 lesson builder. Site requests resolved 2026-12-01 by the site owner (Request; a note under each).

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

**Site owner, 2026-12-01: resolved.** Site half: `parseFrontMatter` in `site/lib/md.mjs` splits at the commas outside double quotes and compares the unquoted text with `chapter.json` (`splitFlowList`; tests in `site/test/requests.test.mjs`). The engine's reader accepts the same spelling. Restore `{ x := … }` as `"{ x := … }"`.

## Integrator resolution (2026-12-01)

**Resolved without respelling.** Both front-matter readers now accept quoted flow items (site `splitFlowList`, engine `Common.FrontMatter`, this round), so `{ x := … }` keeps its spelling. 02-01's front matter lists `"{ x := … }"` again, with the new 02-01 items (`"{ s with x := … }"`, `α × β`, `&&`, `||`, `!`). `./prove dev gen --check` and the site build report no 02-01 mismatch.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request (engine):** **Resolved (engine half).** `Common.FrontMatter` splits a flow list at commas outside double quotes and keeps a quoted item's text unquoted, so `"{ x := … }"`, `"⟨hp, hq⟩"`, `"[C α]"`, `"f(x, y)"` and `"deriving Repr, BEq, DecidableEq, Hashable"` are single items; a ` #` comment is cut only outside quotes and outside the list's brackets (so `#eval` and `#[…]` stay items); unquoted list items may start with `{`, `@`, `!`, `%`, `*`, `>`, `&`, `|` or a backtick (`{α}`, `@f`, `>>=`). Build-time `#guard`s. `./prove dev gen --check` now reports only the lessons whose front matter still needs quotes (01-03 `f(x, y)`, 02-02 `[a, b]`, 03-02 `⟨hp, hq⟩`, 06-04 `⟨w, h⟩`) or the restore (01-04 `{α}`, 02-01 `{ x := … }`, 02-05, 09-06). Site: `site/lib/md.mjs` must read the same quoting.

## Chapter applied (2026-12-01, chapter 02 fixer, round 3)

**Restore: resolved.** `lessons/01-structures-and-counting-inhabitants.md` lists `"{ x := … }"` as the second construct again, `constructs: [structure, "{ x := … }", ⟨…⟩, s.f, .1, .2, open, "{ s with x := … }", α × β, "&&", "||", "!"]`, quoted as the site owner's note asks; the integrator's round put it back, and this round checked it on the real tree. `./prove dev gen --check` reports no chapter 02 problem, `node site/build.mjs` reports no chapter 02 error or warning (in particular no "constructs differs from chapter.json" for 02-01), and `node scripts/ci/split-check.mjs` agrees with `chapter.json`. No workaround is left: the REASON text that taught `{ x := … }` without listing it was already the planned teaching, so it stays.
