<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Goal Tree nodes omit hypotheses, and the tree clips on phones

Status: open question (site owner: `site/lib/figgen.mjs`). Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

The generated trees `:::tree 05-connectives/examples/AndSwap` (05-01) and `:::tree 05-connectives/examples/OrSwap` (05-02) draw each node with its target only. `obtain` and `rcases` change only the hypotheses, so in the tree they look like steps that do nothing. At 360 px the tree is wider than the content column and clips with no visible cue that it scrolls.

## What chapter 05 did

Each tree sits next to a `:::state … both` of the step that changes the hypotheses, and the prose says once that tree nodes leave the hypotheses out.

## Request

1. Show the hypothesis delta on each node (for example "+ hp : p, − h"), from the `before`/`after` hypotheses in `generated/states/`.
2. A phone layout (vertical tree) or a visible scroll affordance under 760 px.
