<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41-00 Requests from lesson 41-00 (equivalence relations and quotients, bridge)

Status: open (integrator: §1 to §3; chapter 41 lead: §4). §1 is **blocking** for `41-00-ex2m` only. Recorded 2026-12-08 by the 41-00 lesson builder.

## §1 `Quotient.lift₂` and the other pending quotient rows (BLOCKING for 41-00-ex2m)

**Evidence.** `./prove check 41-00-ex2m --reference` in the repository:

```text
goal not met: expected pass, got 1 failed check
  policy: `Quotient.lift₂` is a real library name, but it is not introduced in the course yet, so it cannot be used here; write it from what the course has introduced (line 28, AddMod7.add7)
```

On a scratch copy whose `generated/constructs.core.json` had hand-added entries for `Quotient.lift₂`, `Quotient.exact`, `Quotient.ind` and `Equivalence` at 41-00 (the chapter 36 method), the same command printed "goal met: pass, checked by the kernel against the locked statement (no sorry; axioms: propext, Quot.sound; statement matches; definitions unchanged; vocabulary respected; tactics within the 41-00 policy)". The other three items pass `--reference` in the repository as they stand.

**What the lesson does now.** Front matter `constructs` is exactly chapter.json's list. `Quotient.exact`, `Quotient.lift₂`, `Equivalence` and `≈` appear in prose as code spans, in unpoliced demos (`QuotientCards`, `RelationCards`, `Buckets`), in the worked file `examples/BucketProofs.lean` (`two_ne_three` uses `Quotient.exact`, `add5` uses `Quotient.lift₂`) and in supplied, locked statements (`Equivalence sameLast` in 41-00-ex1). Learner regions write only `Quotient.lift₂` (41-00-ex2m, unavoidable: a nested `Quotient.lift` would need `funext` and `Quotient.ind`).

**Request.** The rows of `DECISIONS/open-41-construct-rows.md` §1 (41-00 row: `Quotient.exact`, `Quotient.ind`, `Quotient.lift₂`, `Equivalence`, `Equivalence.refl/symm/trans`, `≈`). Until they land, `node scripts/ci/referenced-items.mjs` will report `41-00-ex2m`; a dated exception there is the integrator's call.

## §2 Misconception placements for M7 and M28 at 41-00

**Evidence.** The brief tags commit a's `sorry` distractor `misc=M7` and the "no goal" distractor of commit b fits M28 ("`exact` and `apply` are interchangeable"). `node site/build.mjs` refused both: "misc=M7 is tested here, but site/misconceptions/M7.json has no placement for 41-00; add { "lesson": "41-00", "note": "revisit" } … there and in chapter.json" (the same for M28).

**What the lesson does now.** Commit a, choice "Yes, if the proof obligation is left as `sorry`", carries `misc=lift-needs-no-proof`; commit b, choice "No goal: `Quotient.sound` closes it.", carries `misc=quotient-sound-gives-equality`. Their feedback lines already explain the M7 and M28 beliefs.

**Request.** Add `{ "lesson": "41-00", "note": "revisit" }` to `site/misconceptions/M7.json` and `M28.json`, and the same placements to 41-00 in `chapters/41-under-the-hood/chapter.json`.

| Restore | File | Change |
|---|---|---|
| §2 | `lessons/00-equivalence-relations-and-quotients-from-zero.md` | commit a choice w: `misc=M7`; commit b choice z: `misc=M28` |

## §3 Generated files left stale

`./prove dev gen --check` reports `chapters/41-under-the-hood/PREDICT.md` and `solutions/chapters/41-under-the-hood/PREDICT-ANSWERS.md` stale (with 42, 45, `drills/CARDS.md` and `generated/short-urls.json`, from parallel builders). The 41-00 builder did not run `./prove dev gen`, because it rewrites other chapters' files. Request: the integrator runs it once the parallel round ends.

## §4 Chapter files created by this lesson (lead, FYI)

- `chapters/41-under-the-hood/HINTS.md` and `CONCEPTS.md` did not exist; this builder created both with the chapter header and the 41-00 section only. With `HINTS.md` present, the site lint now asks for `### 41-gate hint 1` to `4` (the gate builder's sections).
- Two demos added for this lesson: `demos/RelationCards.lean` (the `Equivalence` field cards and how core prints a class) and `demos/SufficesTooStrong.lean` with its sidecar (the attempt read by `41-00-st`, `expect = "error decide-failed"`).
- Kills items and setoids: check 11 treats a data definition named in a `kills` statement as an object the learner's definition may not use, and a setoid is data. So `41-00-ex2` and `41-00-ex2m` state their kills with supplied helpers (`bucket t`, `cls a`) and their READMEs tell the learner to build classes with `Quotient.mk`. A gate or later item that grades a lifted definition by kills needs the same pattern.

## §5 Figure I103: route the highlighted arrows from the block border (fixer round 2, 2026-12-08)

Status: open (chapter 32 owner; I103 is drawn and owned by chapter 32). Not blocking.

**Evidence.** The round-2 review of 41-00, where I103 is borrowed (`:::figure I103` in REASON, "the natural numbers split into five blocks by their remainder"), found that the highlighted arrows from the "remainder 2" block to the quotient cross the block itself, over the numerals the caption points the reader to (`math/chapters/32-sets-and-functions/figures/I103-…svg`).

**What the chapter does now.** Nothing: chapter 41 does not edit a figure another chapter owns, and keeps the placement.

**Request.** Chapter 32: start the highlighted arrows at the border of the "remainder 2" block (its right or bottom edge) rather than inside it, so that no arrow passes over a numeral; check at 390 px, light and dark.

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§1:** landed with `open-41-construct-rows.md` §1; `41-00-ex2m --reference` passes.
- **§2:** M28 now has `{ "lesson": "41-00", "note": "revisit" }`, and 41-00 commit b choice z tests `misc=M28`. M7 is not placed: commit a no longer has a `sorry` choice (fixer round 1 rewrote it), so no 41-00 commit tests M7. The three quotient beliefs are now M98 to M100 (`open-41-shared-misconceptions.md`), tested in commits a and b.
- **§3:** `./prove dev gen --check` reports every generated file up to date.
- **§5:** I103 redrawn (chapter 32's file, as the owner of the integration): the two highlighted arrows start at the bottom edge of the "remainder 2" block under 2 and under 7 and run below it to the class, so no arrow crosses a numeral; the label `⟦2⟧ = ⟦7⟧` moved above the point, and the rows below moved down 12 units (viewBox 300 × 424). Checked in Chromium at 390 px on 41-00 (light) and 32-05 (dark): no arrow over a numeral, no sideways scroll.
