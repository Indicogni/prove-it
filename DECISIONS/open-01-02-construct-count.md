<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01-02 Lesson 01-02 schedules nine constructs, with `Nat` twice

Status: open. Blocking for 01-02's "lint: 0 errors" (§16.2). Owner: the integrator (the 01-02 row of `generated/schedule.constructs.json` and the matching list in `chapters/01-values-types-functions/chapter.json`, in one change), or the site (`isLibraryConstant` in `site/lib/lint.mjs`). Same family as `DECISIONS/open-01-03-front-matter-constructs.md` and `open-02-02-front-matter-constructs.md`. Recorded 2026-12-01 by the 01-02 lesson builder. Site requests resolved 2026-12-01 by the site owner (Request; a note under each).

## Evidence

`chapter.json` and the construct schedule give 01-02 the list `[Nat, Int, Bool, String, Nat, #check, (e : T), /, -]`. Written exactly so in `lessons/02-every-value-has-a-type.md`, `node site/build.mjs` reports:

```text
error    chapters/01-values-types-functions/lessons/02-every-value-has-a-type.md:1  at most six new constructs per lesson, library constants aside (found 9, §3.7)
```

Two causes:

1. **The duplicate.** `Nat` appears twice in the row (the split from the full design kept it twice), so the list has eight distinct items, counted as nine.
2. **Types counted as syntax.** The lint treats only dotted names as library constants, so the four types `Nat`, `Int`, `Bool` and `String` count toward the cap of six. They are library constants (§3.7 rule 1 lists constants "too, but [they] do not count toward the six"). Without them the lesson has four constructs: `#check`, `(e : T)`, `/` and `-`.

## What the lesson does now

The front matter copies the schedule exactly, duplicate included, as the chapter 01 lead asked, so the error stays in the build. The lesson teaches every item: the four types (REASON, "One value, one type", with figure I192), `#check` (LAB and REASON), the ascription `(e : T)` (COMMIT and REASON), `/` and `-` (REASON, figures I19 and I193).

## Request

Preferred: drop the second `Nat` from the 01-02 row, and count the type constants `Nat`, `Int`, `Bool`, `String` as library constants in the cap (for example by checking each item against the construct registry's constant rows rather than by the dot). Either change alone does not clear the error: eight distinct items still exceed six.

**Restore when resolved:** set the front matter `constructs` line to the new schedule row, rerun `node site/build.mjs`, `./prove dev gen --check` and `node scripts/ci/split-check.mjs`, and record the verdict lines in `AUDIT-LOG/01.md`.

**Site owner, 2026-12-01: resolved.** Cause 2: the cap counts the items the construct registry marks `counts: true`, read from `generated/constructs.*.json` and, for tokens still waiting for their schedule row, `tools/registry/constructs.*.json`; each distinct item counts once; an unregistered item counts unless it is a dotted constant. The error lists the counted items. With the registry and schedule as they stand on 2026-12-01, `node site/build.mjs` reports no cap error in chapter 01.

## Integrator pass, 2026-12-01

Cause 1 fixed: the duplicate `Nat` is gone from the 01-02 row of `generated/schedule.constructs.json`, from 01-02's `constructs` in `chapter.json` and from the lesson's front matter, in one change. `node scripts/ci/split-check.mjs` says "all data files agree"; `./prove dev constructs --check` says "up to date". The site now reports "found 8". Cause 2 stays open for the site owner. The engine registry already marks `Nat`, `Int`, `Bool` and `String` `counts: false` (`tools/registry/constructs.core.json`), so the lint could read the `counts` field of `generated/constructs.core.json` instead of looking for a dot. With that change 01-02 counts four, 01-03 counts six (`f(x, y)` is `counts: false`) and 01-06 counts four registered constructs (`open`, `protected`, `section … end`, `variable`), with `open … in`, `private`, `export` and `:::deeper` not yet in the registry; marking `export` and `:::deeper` as not counted (`open-01-06-construct-count.md` §1) brings it to six.

## Fixer round 1 (2026-12-01)

Cause 2 still open: count the type constants `Nat`, `Int`, `Bool`, `String` as library constants (the registry marks them `counts: false`). Note for the integrator: the rows of `open-01-construct-rows.md` would add fourteen items to 01-02; see the round-1 arbiter note there before landing them, so that this lesson does not move further over the cap.
