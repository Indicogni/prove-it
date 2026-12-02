<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 Construct schedule and cap: what chapter 01 needs from the integrator (round 2)

Status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); item 5 resolved 2026-12-01 by the owner (DECISIONS/0006 #3); otherwise open question (integrator; the site owner for the lint items 2 and 3). **Blocking** for chapter 01's "lint: 0 errors" (§16.2). Recorded 2026-12-01 by the chapter 01 fixer (round 2). Builds on `open-01-02-construct-count.md`, `open-01-03-front-matter-constructs.md`, `open-01-04-front-matter-constructs.md`, `open-01-06-construct-count.md`, `open-01-integrator-requests.md` §7 and `open-01-construct-rows.md`; one file so that one change can settle them together. Site requests resolved 2026-12-01 by the site owner (Request; a note under each).

## Evidence

`node site/build.mjs`, chapter 01 errors after the round-2 fixes:

```text
error  …/00-lean-for-people-who-write-proofs.md:1  at most six new constructs per lesson, library constants aside (found 8, §3.7)
error  …/02-every-value-has-a-type.md:1  at most six new constructs per lesson, library constants aside (found 14, §3.7)
error  …/03-functions-and-arrows.md:1  at most six new constructs per lesson, library constants aside (found 8, §3.7)
error  …/03-functions-and-arrows.md:1  constructs [def, fun x => …, →, f x y, f(x, y), if … then … else, (· + 1)] differs from the schedule in chapter.json [def, fun x => …, →, f x y, f(x, y), if … then … else, (· + 1)] (§4.3)
error  …/04-implicit-arguments.md:1  constructs [@f, (α := Nat), set_option, autoImplicit] differs from the schedule in chapter.json [{α}, @f, (α := Nat), set_option, autoImplicit] (§4.3)
```

and `node scripts/ci/split-check.mjs` reports that 01-00, 01-01, 01-02 and 01-06 disagree with `generated/schedule.constructs.json` (the proposals below).

## What the chapter does now

- 01-00, 01-01, 01-02: the operator rows of `open-01-construct-rows.md` are proposed in `chapter.json` and front matter (`+`, `*` at 01-01 and 01-00; `<`, `≤`, `≥`, `true`, `false`, `-x` at 01-02 and 01-00).
- 01-06: `:::deeper` (a site directive, not Lean syntax) and `export` are dropped from `constructs`. `export` now appears only in a `:::deeper` fold, from `demos/ExportNames.lean`, which is marked `-- @readonly` (§3.7 rule 7). The lesson's cap error is gone.
- 01-03, 01-04: unchanged; neither front matter can spell its schedule row (comma, braces).

## Request (one change)

1. **Promote the proposals** into `generated/schedule.constructs.json`: add the operator items to the 01-01 and 01-02 rows; drop `:::deeper` and `export` from the 01-06 row (and its text: "`export` only in a `:::deeper` fold, read only"); add a 01-00 row (`open-01-integrator-requests.md` §7, plus the operator items). Then `./prove dev constructs`.
2. **Count by the registry, not by spelling.** The lint's `isLibraryConstant` counts any undotted item, so `Nat`, `Int`, `Bool`, `String` (registry `counts: false`, constants) and `true`, `false` (constants `Bool.true`, `Bool.false`, `counts: false`) count toward the six, and so do the input abbreviations `\and`, `\to` (registry `counts: false`, reading only). Read `counts` from `generated/constructs.core.json`.
3. **The 01-03 key collision.** The site splits `f(x, y)` at its comma (eight items, "found 8"), and the mismatch line prints two identical lists. The registry keys of `(· + 1)` (`cdot-fun`, `cdot-dot`) collide on one token. Accept a quoted item with a comma in both front-matter readers, or respell the key (for example `f(x,y)` or `call-with-pair`) in the registry, the schedule and `chapter.json` together; and print the list difference, not both lists.
4. **01-04's `{α}`**, as `open-01-04-front-matter-constructs.md`: re-tested in round 2, the site parser still refuses braces even inside quotes.
5. **01-00's cap.** A fast-lane lesson covers 01-01 to 01-05 by design; exempt `lane: math-fast` from the cap of six (§7 of `open-01-integrator-requests.md`).
6. **01-02 after items 1 and 2.** Counted by the registry, 01-02 holds `#check`, `(e : T)`, `/`, `-`, `<`, `≤`, `≥`, `-x`: eight, still over six. The chapter cannot move a section to fix it without losing what the lesson is for: the cast-and-refund part of REASON (the fixer's first candidate) introduces no listed construct, so moving it changes no count. Pick one: (a) one registry entry for the comparison family `<`, `≤`, `≥` (one reading, "compare"), which brings 01-02 to six; (b) schedule `<`, `≤`, `≥` at 01-03, where `if` first uses a comparison, and move 01-02's "Comparisons answer yes or no" section and the quota check's `≥` there (01-03 is at the cap too, so this needs item 3 first); or (c) rule that `-x` and the numeric literals it decorates count as one with `Int`. The chapter will apply whichever you choose in the same change.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #3).** Item 5 accepted with a bound. A `lane: math-fast` lesson is exempt from the cap of six new constructs, and its `constructs` may list only items that the lessons it replaces introduce (AUTHORING §3.7 rule 1, amended). The site lint needs the exemption and the subset check; the integrator gives 01-00 the union row (item 1).

**Site owner, 2026-12-01: resolved.** Items 2 and 3 (site). 2: the cap reads the registry's `counts` field (`Nat`, `Int`, `Bool`, `String`, `true`, `false`, `\and`, `\to` and `f(x, y)` do not count). 3: quoted items with commas parse, and the mismatch message prints the difference ("missing …; not in the schedule …; repeated …"), not two lists. Item 5: a `lane: math-fast` lesson is exempt from the cap and is checked against the union of the `constructs` of the lessons it replaces (`site/paths.json` `math_fast_lane`).

## Integrator resolution (2026-12-01)

- **1: resolved.** The proposals are promoted: the operator items at 01-01 and 01-02, the 01-06 drop, and a 01-00 row that is the union of the 01-01 to 01-05 rows (DECISIONS/0006 #3). `split-check` reports none of 01-00, 01-01, 01-02, 01-06.
- **3 (keys): resolved.** `f(x, y)` is dropped (`open-01-03-front-matter-constructs.md`). The two registry entries `cdot-fun` and `cdot-dot` share the key `(· + 1)` by design: one key may name several syntax kinds, as `do` and `structure` do, and the cap counts the key once. No respelling.
- **6: resolved, option (a) with (c).** The registry counts the comparison family once, on `<` (`≤`, `>`, `≥` are `counts: false`), and counts `-x` and string literals with their types (`counts: false`). 01-02 counts six: `#check`, `(e : T)`, `/`, `%`, `-`, `<`. No section moves. The site's cap reads `counts` from the registry (site owner, this round).
