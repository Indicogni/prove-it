<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01-04 The construct `{α}` cannot be written in lesson front matter

Status: resolved 2026-12-01 (site owner: quoted and brace items parse; chapter 01 fixer round 3: `{α}` restored and verified, "Chapter restore", below). Before: open. Same cause as `DECISIONS/open-02-01-front-matter-constructs.md` (one fix resolves both). Blocking for 01-04's "lint: 0 errors" (§16.2). Owner: site (`site/lib/md.mjs` `parseFrontMatter`) and engine (the front-matter reader behind `./prove dev gen`), or the integrator (the token's spelling in `chapter.json` and `generated/schedule.constructs.json`). Recorded 2026-12-01 by the 01-04 lesson builder. Site requests resolved 2026-12-01 by the site owner (Request; a note under each).

## Evidence

`chapter.json` and the schedule row for 01-04 list `constructs: [{α}, @f, (α := Nat), set_option, autoImplicit]`. The flow-list parser rejects any item that contains `{` or `}`, so the exact list cannot be written. With `{α}` left out, `node site/build.mjs` reports one error for the lesson:

```text
error    chapters/01-values-types-functions/lessons/04-implicit-arguments.md:1  constructs [@f, (α := Nat), set_option, autoImplicit] differs from the schedule in chapter.json [{α}, @f, (α := Nat), set_option, autoImplicit] (§4.3)
```

The engine's reader (`tools/Common/FrontMatter.lean`, `scalar`) has a second limit: it refuses an unquoted item that starts with `@`, so `[@f, …]` made `./prove dev gen --check` report "front matter does not parse" for the lesson. A double-quoted item, `"@f"`, passes both readers (the site strips the quotes). `"{α}"` passes the engine's reader but not the site's, which refuses braces even inside quotes.

## What the lesson does now

`lessons/04-implicit-arguments.md` lists `constructs: ["@f", (α := Nat), set_option, autoImplicit]`, so the front matter parses in both readers and `dev gen` reads the commits. The lesson teaches `{α}` in REASON ("Curly braces: Lean fills the argument") as planned.

**Restore when resolved:** put `{α}` back as the first item, `constructs: ["{α}", "@f", (α := Nat), set_option, autoImplicit]` (quoted, if quoting is the fix), or the respelled token if the integrator renames it.

## Request

As in open-02-01: accept double-quoted flow-list items that contain braces, brackets or commas in both front-matter parsers, comparing the unquoted text with `chapter.json`; or respell the token without braces (for example `implicit binder`) in `chapter.json`, the schedule data and the registry row together.

**Site owner, 2026-12-01: resolved.** `parseFrontMatter` splits a flow list at the commas outside double quotes, as the engine's reader now does: `{α}` and `@f` may be written unquoted, and a token holding a comma or a bracket is written quoted (`"{ x := … }"`). The front matter compares the unquoted text with `chapter.json`.

## Fixer round 1 (2026-12-01)

The fixer tried the respellings: `"f(x, y)"` in 01-03 and `"{α}"` in 01-04. `node site/build.mjs` then reported, for 01-03, "constructs [def, fun x => …, →, f x y, "f(x, y)", if … then … else, (· + 1)] differs from the schedule" (the site splits on the comma inside the quotes), and for 01-04, "flow list for "constructs" may hold only scalars" and "missing front-matter key "constructs"" (the site refuses braces even inside quotes). Both lessons are back to the spelling above. The request stands; no chapter-side spelling passes both readers.

## Chapter restore (2026-12-01, chapter 01 fixer, round 3)

**Resolved.** `lessons/04-implicit-arguments.md` lists `constructs: ["{α}", "@f", (α := Nat), set_option, autoImplicit, Type]`, `{α}` first, which equals the 01-04 row of `chapter.json` and the schedule (`Type` was added at 01-04 by the integrator). Both readers accept it: `node site/build.mjs` reports nothing for 01-04, `./prove dev gen --check` has no chapter 01 line, and `split-check` says "all data files agree". The items stay quoted; the site owner's note allows them unquoted too, and the quoted form is the one both readers were tested with. Recorded in `AUDIT-LOG/01.md` (fixer round 3); the restore row there is struck.
