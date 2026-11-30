<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Goal Tree support for dead-end branches with badges

Status: open question (site owner: `site/lib/figgen.mjs`). Recorded 2026-11-29 by the chapter 05 fixer, round 1.

## Evidence

Figure I12 used to hand-draw goal states for a wrong choice in `or_swap`, against AUTHORING §3.6 rule 5 (pictures of Lean behaviour are generated). The round-1 review asked for the goals to come from generated data. `:::tree` renders a proof that succeeds; it cannot show a branch that ends in `sorry` after a CHOICE, marked as a dead end, next to the branch that succeeds.

## What chapter 05 did

I12 is now a conceptual diagram with no Lean text: a SAFE edge, a CHOICE fork, a provable branch and a dashed dead-end card, each move with its circle or diamond badge and its word. The real states come from `:::state 05-connectives/demos/DeadEnd@s3 both` and `:::tree 05-connectives/examples/OrSwap` beside it.

## Request

`:::tree <key> dead=<key>@<anchor>`: draw the tree of the first key, and graft the branch of the second (generated from `generated/states/`) at the matching goal, styled as a dead end (dashed `.fig-card.failed`), with SAFE and CHOICE badges on the edges from the step labels.
