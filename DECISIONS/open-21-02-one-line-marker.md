<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-21-02 A one-line answer that keeps its GAP marker is read as "unanswered"

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: no wrong answer passes; the learner gets a confusing message instead of the marker message. Recorded 2026-12-01 by the 21-02 lesson builder.

## Evidence

Scratch copy of the repository (since deleted), `21-02-ex1` (`chapters/21-invariants-in-types/exercises/02-ex1-a-shard-count-above-zero/ShardMod.lean`) with the protected solution copied over the starter and one marker put back on a one-line proof region:

```text
  -- >>> GAP g2 (warm-up): both sides compute to the same number.
  rfl -- GAP
  -- <<< GAP g2
```

`./prove --root <scratch> check 21-02-ex1` prints:

```text
starter state not as expected: expected sorry shardOf shardOf_lt kills_17 shardOf_lt_witness, got pass
```

The same with `exact Nat.mod_lt key shards.property -- GAP` in `g1`, and with `rfl -- GAP` in `21-01-ex1` (`kills_short`). With the marker on a multi-line region (`21-02-ex2` `g3`, `21-02-st` `g1`) or on a definition region whose header is inside the region (`21-02-ex1` `s1`), the expected line appears: "g3 still has its GAP marker; delete it when you have written your answer."

Cause, read in `tools/Prove/Refine.lean` (the `clean` branch of the starter case): a region whose only non-blank lines satisfy `Gap.isPlaceholder` counts as "holding only its marker" (meant for a `meta` item's `-- GAP` comment line), and `Gap.isPlaceholder` matches any line ending in `-- GAP`, so the answered line `rfl -- GAP` counts too. With every other region answered, the file is then compared with the starter's `expect` and reported as a starter mismatch.

## What the chapter does now

Nothing changes in the items: the starters, solutions and READMEs are as designed, and the walk's "marker left" row was run on a multi-line region of each item.

## Request

Treat a region as unanswered only when its non-blank lines are exactly the starter's placeholder (`sorry -- GAP`) or a bare `-- GAP` comment line; a line with other code before `-- GAP` is an answer with its marker left, reported by `Gap.markerLeftMessage`.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved in `tools/Prove/Refine.lean`: a region is unanswered only when its lines are the bare marker of a `meta` item (`-- GAP` alone); a finished line that kept its marker (`rfl -- GAP`) is an answer with its marker left, reported "g1 still has its GAP marker; delete it …" (selftest row 276).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified, selftest row 276). No engine item open.
