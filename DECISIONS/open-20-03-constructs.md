<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20-03 Construct rows for lesson 20-03

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: schedule rows; engine owner: registry demos). Not blocking: every 20-03 item sets `search = true`, as `DECISIONS/open-20-requests.md` §3 allows. Recorded 2026-12-01 by the 20-03 lesson builder.

## Evidence

`./prove check 20-03-ex1 --reference`, `20-03-ex2 --reference` and `20-03-st --reference` print "goal met: pass … tactics within the 20-03 policy" with `search = true`. The lesson names every constant below in code spans, not `{{name …}}`, because none has a row; each has its `#check` or `#print` card pinned under `#guard_msgs` in `chapters/20-programs-that-do-things/demos/CostModelCards.lean` (or, for `EquivBEq` and `LawfulHashable` through `#synth`, in the lead's `demos/HashMapLawful.lean`).

## What the lesson does now

Code spans for the constants; `#check` cards in fences from `demos/CostModelCards.lean`; `search = true` with the comment "constants wait for DECISIONS/open-20-requests.md §3" in each item's `check.toml`.

## Request

The lead's §3 row for 20-03 covers most of what the lesson uses. Changes for 20-03:

| Constant | Change | Why |
|---|---|---|
| `Array.toList_modify` | add (reading only) | REASON shows its card: `modify` on an array is `modify` on its list |
| `instEquivBEqOfLawfulBEq`, `instLawfulHashableOfLawfulBEq` | add (reading only) | REASON quotes the `#synth` answers and the card of the second |
| `PartialEquivBEq`, `ReflBEq` | add (reading only) | they appear in the `#print EquivBEq` card of the `:::from-math` sidebar |
| `Array.set` | keep, reading only | shown by `#print`, never written by a learner in 20-03 |
| `Array.replicate`, `dbgTraceIfShared` | keep, reading only | they appear only in the quoted `demos/SharedCopy.lean` |
| `Std.HashMap.getD_insert` | keep | the Core's reference (`20-03-ex2`, `bump_other`) names it |

When the rows land, the lesson can turn the code spans into `{{name …}}` and the items can drop `search = true`, except `20-03-ex1`, where finding the lemma is the exercise.

## Integrator, branch fixes (2026-12-02)

Resolved with the chapter's rows (see `open-20-requests.md`, integrator section): the names of this file have rows at their lesson, reading-only where this file says so, and the items dropped `search = true` (except 20-03-ex1). Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Registry entries for the landed rows exist (`./prove dev constructs --check` clean). No engine item open.
