<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-32-05 `{{name Setoid}}` resolves to the core entry only (site)

Status: resolved 2026-12-08 by the site owner; the chapter applied the restore the same day (below). Before: open (site owner). Not blocking. Recorded 2026-12-08 by the Phase 3 content fixer, from the Phase 3 gate's open advice (`docs/BUILD-STATUS.md`).

## Evidence

`node site/build.mjs` warned at `math/chapters/32-sets-and-functions/lessons/05-finset-versus-set-relations-and-quotients.md:219`: "{{name Setoid}} is first introduced in 41-00, after 32-05 (§3.7)".

The lesson does introduce `Setoid`: its front matter lists it in `constructs`, the math schedule row of 32-05 in `generated/schedule.constructs.json` lists it, and the math registry entry in `generated/constructs.math.json` says `"introducedBy": [{"path": "*", "lesson": "32-05"}]`. The lesson teaches it from first principles at that line: a pinned `#print Setoid` card, then a reading of its two fields (`r`, the relation, and `iseqv`, the proof that it is an equivalence) and of the word `class`, before any use of `Quotient`.

The cause is in `site/lib/registry.mjs`, `constructIndex`. For a constant registered in both packages, the first registry read (`constructs.core.json`, `introducedBy` 41-00, the software bridge) wins, and the math entry's `introducedBy` is dropped (`if (!constants.has(e.constant)) constants.set(...)`). The schedule rows are merged into `firsts` only for dotted names (`looksConstant(it) && /\./.test(it)`), so `Setoid`, which has no dot, keeps only 41-00. Dotted names such as `Quotient.exact` are not affected.

## What the chapter does now

Line 219 writes `` `Setoid` `` as a code span instead of `{{name Setoid}}`. The text and the `#print` card are unchanged; the page loses only the link to the reference entry. No other `{{name …}}` in the math lessons names an undotted constant registered in both packages.

## Request (site)

In `constructIndex`, merge the `introducedBy` of a constant that appears in more than one registry (`mergeFirsts`), or merge schedule rows for undotted constants too. Then restore `{{name Setoid}}` at 32-05 line 219.

## Site owner, 2026-12-08 (Mastery pre-flight): resolved

`constructIndex` in `site/lib/registry.mjs` now merges the introducing lessons of a constant that more than one registry lists: `Setoid` keeps the core entry's text and both 41-00 and 32-05, so `{{name Setoid}}` at 32-05 links to the reference entry without a warning (test in `site/test/mastery.test.mjs`). The chapter may restore `{{name Setoid}}` at line 219.

## Chapter applied (2026-12-08)

`{{name Setoid}}` restored at 32-05 line 219; `node site/build.mjs` gives no warning for 32-05.
