<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35-05 A misconception placement for 35-05's first COMMIT

Status: open (integrator: `site/misconceptions/M18.json` and the `misconceptions` list of 35-05 in `math/chapters/35-limits/chapter.json`, in one change). Not blocking. Recorded 2026-12-02 by the 35-05 builder.

## Evidence

The brief for 35-05 tags the third choice of COMMIT a, "It depends only on how the quantifiers are written, not on what they say.", with `misc=M18` (quantifier order is cosmetic). `node site/build.mjs` reports:

```text
error    math/chapters/35-limits/lessons/05-continuity-and-big-theorems-as-tools.md:38  misc=M18 is tested here, but site/misconceptions/M18.json has no placement for 35-05; add { "lesson": "35-05", "note": "revisit" } (or "preview") there and in chapter.json
```

## What the chapter does now

The choice carries `misc=continuous-means-uniform` (a 35-05 local tag whose belief is the same mistake in this lesson's setting: the order "for every point, there is a window" read as "there is a window, for every point"). Its `feedback:` explains the M18 belief in words. The lesson already has the M18 lesson's content in REASON (`:::lean src=math/chapters/35-limits/demos/DeltaBeforeX.lean`, figure I14).

## Request

Add `{ "lesson": "35-05", "note": "revisit" }` to `site/misconceptions/M18.json` and `{ "id": "M18" }` to the 35-05 `misconceptions` list in `chapter.json`. When it lands, the 35-05 builder (or the integrator) changes the tag back to `misc=M18` and turns the `:::lean` DeltaBeforeX callout into `:::misconception M18 src=math/chapters/35-limits/demos/DeltaBeforeX.lean` (it already sits after the COMMIT reveal that tests it), and appends "Chapter applied" here.

## Integrator, branch fixes (2026-12-02)

Resolved: M18 has `{ "lesson": "35-05", "note": "revisit" }` and 35-05's `chapter.json` lists it; commit a's choice uses `misc=M18`, the DeltaBeforeX block is now `:::misconception M18 src=…`, and the local tag `continuous-means-uniform` is gone. Chapter applied.
