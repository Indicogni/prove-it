<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-24 Proof Theater: container and alternative steps read "goal closed"

Status: resolved on the site side 2026-12-02 (site owner); no extractor change needed. Before: open, not blocking. Owner: the engine owner (state extractor, `tools/`) and the site owner (Proof Theater lab, `site/lib`). Filed 2026-12-02 by the chapter 24 fixer (review round 2).

## Evidence

`generated/states/24-round-trips/examples/TakeExactLemmas.json`, theorem `takeExact_sound` (the 24-03 lab). The extractor records the whole `induction n generalizing xs chunk with … | succ n ih => …` block as step 1 (anchor `t1`, kind `induction`), with `closed: ["g13"]` and `after: []`. The lab therefore shows that step's card as "goal closed, no goals left", before any case has run. The alternative headers (`| zero =>`, `| succ n ih =>`, `| nil =>`, `| cons x tl =>`, kind `alt`) are steps with `after: []` too, so each also reads "goal closed". The hypothesis `ih` first appears in the `before` state of the `| succ n ih =>` step (step 8).

The same holds for `induction ps with` in `examples/StreamRoundTrip.lean` (24-02 lab, `decodeN_encodeAll`) and for `cases xs with` inside `takeExact_sound`.

Review round 2 found the 24-03 lab text pointing the reader at the `induction` line to read `ih`, where the card says the goal is closed and shows no `ih`.

## What the chapter does now

The 24-03 and 24-02 lab texts say that the `induction` line's card sums up the whole block below it, and point at the `| succ n ih =>` step (24-03) and at the steps inside the `cons` case (24-02) by their text.

## Request

For a step of kind `induction`, `cases`, `match` or `alt`, show the goals the step opens (the case goals, with `ih`), not "goal closed, no goals left". A container step whose `after` is empty because its own children closed every goal could read "this block closes the goal; its cases follow", and an `alt` step could show its `before` state as the state the case starts from.

## Site owner, 2026-12-02 (branch round): resolution

Landed in `site/lib/state-parse.mjs` (`stepTree`, `shownGoals`, `theoremTally`), `site/lib/goal.mjs` and `site/assets/labs/proof-theater.js`: a block step (`induction … with`, `cases … with`, `fun_induction`, `case`/`next`) shows the cases it opens, with `ih`, and reads "this block closes the goal; its cases follow"; an `| alt =>` step shows the state its case starts from and changes no count; inner steps replay the block, so the whole-theorem line never says fewer goals than the Infoview shows (no lab of the course does now; tests on `TakeExactLemmas.takeExact_sound`, `BsearchComplete.bsearch_sound`, `LeaseChecker.replay_reach`). The workaround sentences in the 24-02 and 24-03 LAB texts are replaced by "Its `induction` line shows the two cases it opens …".
