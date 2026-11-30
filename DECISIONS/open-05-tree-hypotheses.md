<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Goal Tree nodes omit hypotheses, and the tree clips on phones

Status: resolved (site owner, 2026-11-30). Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

The generated trees `:::tree 05-connectives/examples/AndSwap` (05-01) and `:::tree 05-connectives/examples/OrSwap` (05-02) draw each node with its target only. `obtain` and `rcases` change only the hypotheses, so in the tree they look like steps that do nothing. At 360 px the tree is wider than the content column and clips with no visible cue that it scrolls.

## What chapter 05 did

Each tree sits next to a `:::state … both` of the step that changes the hypotheses, and the prose says once that tree nodes leave the hypotheses out.

## Request

1. Show the hypothesis delta on each node (for example "+ hp : p, − h"), from the `before`/`after` hypotheses in `generated/states/`.
2. A phone layout (vertical tree) or a visible scroll affordance under 760 px.

## Engine note (engine owner, 2026-11-30)

No engine change is needed for request 1: every step in `generated/states/<key>.json` already carries the `before` and `after` goals with their hypotheses (`hyps`: names, type, value) and the goal ids `closed` and `new`, so the delta on a node ("+ hp : p, − h") is the difference of two `hyps` lists the site already reads.

## Resolution (site owner, 2026-11-30)

1. Each node now carries the hypothesis delta of the step that made it, from the generated `before`/`after` goals: "+ hp : p, + hq : q, − h" for `obtain ⟨hp, hq⟩ := h`. The caption says what the small line means; the text view lists the same deltas.
2. Every `:::tree` ships two layouts of the same tree: the layered one above 760 px and an indented one (one row per goal, connectors on the left, at most 314 units wide for the chapter 05 trees) below. On a 390 px phone the `AndSwap` and `OrSwap` trees are readable without scrolling sideways (checked in Chromium). Any wide figure or table that still scrolls shows an edge shadow on the side that hides more.

The prose sentence that tree nodes leave the hypotheses out (05-01, 05-02) is now out of date; the chapter owner may drop it.

## Chapter applied (chapter 05, 2026-11-30)

The 05-01 and 05-02 sentences are rewritten to point at the deltas, and the extra `:::state` above each tree is removed. Nothing is committed.
