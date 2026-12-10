<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-46: the length of 46-01 (owner, pilot; not blocking)

Status: backlog, not a release blocker: the pilot times 46-01; over 45 minutes, the owner rules between the named split and moving the Core off the clock ("Request"). Recorded 2026-12-09 by the chapter 46 fixer, round 2.

## Evidence

The round-2 review measured REASON trunk prose (outside code, folds, `:::deeper` and `:::from-*`, counting misconception and two-handed blocks and inline code spans) at about 1,940 words in 46-01 and 1,860 in 46-02, against a 1,600 ceiling and a 600–1,200 target, and asked for about 1,300 with `minutes` set honestly (≤ 45). After round 2:

| Lesson | REASON, build lint rule (code spans not counted) | REASON, review rule | On-clock words (reading floor) | Folds | `minutes` |
|---|---|---|---|---|---|
| 46-01 | 1,431 | 1,586 | 3,631 | 548 | 45 |
| 46-02 | 1,446 | 1,581 | 2,555 | 482 | 42 |

Both REASONs are at or under the 1,600 ceiling, not at 1,300. 46-01 gained, by the same review's other findings, a worked table and a concept figure in COMMIT, a self-contained commit b, the cardinal reading of `rank`, the `rank` → `finrank` mapping, the basis proof idea of rank–nullity, the parity definition in the trunk, the `exact?` discovery and the generated instance-search figure. It lost the semilinear, `HasRankNullity`, `ker_ne_bot`, old-name and `Pi.single` folds (to CONCEPTS.md or `:::deeper`) and four separate dimension cards (now one `#check` block and a reading table). An estimate of a first pass of 46-01: about 26 minutes reading 3,631 on-clock words at 140 a minute, 2 for the commits, 5 for the Proof Theater, 3 for the editor experiment, 15 for the Warm-up and Core, 5 for EXPLAIN IT: about 56 minutes, above the 45-minute cap that the build enforces on `minutes`.

## What the chapter does now

`minutes: 45` for 46-01 (the cap) and 42 for 46-02. CURRICULUM fixes two lessons for chapter 46, so neither lesson is split.

## Request

The pilot measures 46-01. If a first pass runs over 45 minutes, the owner rules between a split (for example "Entering an area: finding and reading" and "Rank–nullity as a tool: `rank`, `finrank` and the finiteness hypothesis") and moving the Core exercise off the clock.
