<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08-03 Goal Tree: the goals inside `induction … with` and `case … =>` are not drawn

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); resolved 2026-12-01 by the site owner, in `grow`; the engine half is no longer needed. Before: open (engine and site owner). Not blocking. Recorded 2026-12-01 by the 08-03 builder.

## Evidence

`generated/states/08-induction/examples/TreeMirror.json`, built by `./prove dev facts --only 08`:

- In `size_mirror` (`induction t with | leaf => … | node v l r ihl ihr => …`), step 1 is the whole `induction … with` block: it closes `g1` and lists no new goal. The goals of the alternatives (`g2`, `g3`) first appear as the `before` of later steps, with no parent. `site/lib/figgen.mjs` `grow` attaches children only through `new`, so the Goal Tree of this proof is a single card "closed by induction t with …".
- In `size_mirror_case` (`induction t` then `case leaf => …` and `case node v l r ihl ihr => …`), the `induction t` step (anchor `c1`) lists both new goals, so the tree shows the split. But the `case node … =>` step closes `g11` and lists no new goal; the renamed goal `g12` that the `rw` and `omega` steps act on has no parent, so the tree stops at "closed by case node v l r i…" and the inner steps are not drawn.

## What the chapter does now

Lesson 08-03's `:::lab goal-tree` uses `size_mirror_case`, the first declaration of `examples/TreeMirror.lean`, so the lab shows the split into the `leaf` and `node` goals with the hypotheses the `node` goal gained (what commit a asks). The inner steps of each case are shown by `:::state` blocks in REASON.

## Request

In the extractor (or in `grow`), link the goal a `case … =>` (or a `| ctor … =>` alternative) focuses on to the goal it renames, so that the steps inside each case hang under the case's card. The same applies to `induction … with` and `cases … with` blocks (BUILDER-NOTES already records that they are one extractor step).

**Site owner, 2026-12-01: resolved.** In `grow` (`site/lib/figgen.mjs`): a goal that first appears inside a block hangs under the goal of the step whose source range holds it, labelled with that step; `| ctor =>`, `case … =>` and `next =>` steps focus a goal without closing it. `size_mirror` now draws its `leaf` and `node` cases with their inner steps. The engine half is not needed for the tree.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request (engine):** **No engine change needed.** The site owner resolved it in `grow` (status line above).
