<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03-02 The construct `⟨hp, hq⟩` cannot be written in lesson front matter

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open. Blocking for 03-02's "lint: 0 errors" (§16.2). Same cause as `DECISIONS/open-02-01-front-matter-constructs.md`, which already names this lesson; this file records 03-02's side. Owner: site (`site/lib/md.mjs` `parseFrontMatter`) and engine (the front-matter reader behind `./prove dev gen`), or the integrator (the token's spelling in `chapters/03-statements-are-types/chapter.json` and the schedule). Recorded 2026-12-01 by the 03-02 lesson builder. Site requests resolved 2026-12-01 by the site owner (Request; a note under each).

## Evidence

`chapter.json` schedules 03-02's constructs as `["→", "∧", "⟨hp, hq⟩", "And", "fun h => h"]`. The lesson writes exactly `constructs: [→, ∧, ⟨hp, hq⟩, And, fun h => h]`. The flow-list parser splits items on `,`, so it reads `⟨hp` and `hq⟩` as two items:

```text
error    chapters/03-statements-are-types/lessons/02-a-proof-is-a-value.md:1  constructs [→, ∧, ⟨hp, hq⟩, And, fun h => h] differs from the schedule in chapter.json [→, ∧, ⟨hp, hq⟩, And, fun h => h] (§4.3)
```

(`node site/build.mjs`), and `./prove dev gen --check` reports "`constructs` differs from chapter.json" for the lesson. Quoting the item does not help: the split happens before quotes are read.

## What the lesson does now

The front matter keeps the scheduled list unchanged, so it matches `chapter.json` as soon as the parser accepts the item. The lesson parses (its commits reach `PREDICT.md`); the one error above remains.

## Request

As in open-02-01: accept double-quoted flow-list items that contain `,` in both front-matter parsers and compare the unquoted text with `chapter.json`; or have the integrator respell the token without a comma (for example `⟨hp,hq⟩` or `⟨…⟩ for ∧`) in `chapter.json`, the schedule data and the registry row together. If the token is respelled, 03-02 changes its front matter to match in the same round.

**Site owner, 2026-12-01: resolved.** As `open-02-01-front-matter-constructs.md`: write `"⟨hp, hq⟩"` quoted.

## Integrator note (chapter 03 integrator, 2026-12-01)

Still open after the integration pass. The respelling route is not open to the chapter: besides `chapter.json` and `generated/schedule.constructs.json`, the token is the registry row's name in `tools/registry/constructs.core.json` and `tools/registry/core/Constructs.lean`, which the engine owner holds. The parser fix (quoted flow-list items that contain `,`) is the remaining route. `node site/build.mjs` and `./prove dev gen --check` each still report this one error for 03-02 and no other chapter 03 problem.

## Chapter tried, 2026-12-01 (chapter 03 fixer, round 2)

A review finding asked to quote the item as `"⟨hp, hq⟩"`, as 03-03 quotes `"#print axioms"`. Tried, and reverted: quoting helps only for items without a comma. With `constructs: [→, ∧, "⟨hp, hq⟩", And, fun h => h]`, `./prove dev gen --check` reports "chapters/03-statements-are-types/lessons/02-a-proof-is-a-value.md: front matter does not parse" (worse than before: PREDICT generation for 03-02 depends on it), and `node site/build.mjs` still reports "constructs [→, ∧, "⟨hp, hq⟩", And, fun h => h] differs from the schedule in chapter.json [→, ∧, ⟨hp, hq⟩, And, fun h => h]". The cause is in `site/lib/md.mjs` `parseFrontMatter` (line 86: `inner.split(',')` before quotes are read) and in the engine's front-matter reader. The lesson keeps the unquoted list. Still blocking 03-02's "lint: 0 errors"; the request (quote-aware flow-list split in both parsers, or a comma-free token in the registry) stands. Not closed.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified): the engine reader accepts `"⟨hp, hq⟩"`; 03-02's front matter writes it and `./prove dev gen --check` is clean. No engine item open.
