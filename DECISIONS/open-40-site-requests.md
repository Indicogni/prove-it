<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-40 Site requests from chapter 40

Status: resolved 2026-12-09 by the site owner (§1, see "Resolution"). Recorded 2026-12-08 by the chapter 40 fixer.

## §1 A "dead end" outcome class for the Tactic Predictor

**Evidence.** Lesson 40-03's Tactic Predictor (`labs/models/tactic-predictor/40-dependent-types/examples/TwoValues.json`, data by `./prove dev labs`) labels `rw [h] at xs` as "progress", because the state changed. The lesson's REASON shows that the move is a dead end on this goal: the goal still talks about the old `xs✝`, and the new `xs : Vec Nat 2` cannot help (`demos/RwAtKeepsOld.lean`). The review panel (pedagogy) flagged the mismatch.

**What the chapter does now.** Reveal a of 40-03 says in words that the lab's "progress" label is a dead end here.

**Request.** An outcome class "dead end" (or "progress, but no use") that a model can set per candidate, shown with its own word and shape, so that a lab can say a step succeeded and left a goal no closer to being closed.

## Resolution (site owner, 2026-12-09)

A dead end is the course's judgment, not Lean's, so it lives in the hand-written model and the build lays it over the generated outcome. Per anchor, a model may set `dead_ends: { "<candidate>": "<why>" }` (`labs/models/tactic-predictor/<key>.json`). The build (`deadEnds` in `site/build.mjs`) turns that candidate's result into `dead-end` with the sentence, and fails the build when the candidate is not one of the anchor's candidates, when Lean did not record it as `progress`, or when the sentence is missing; the sentence goes through the prose lint. The engine ignores the key, so `./prove dev labs` output is unchanged and `generated/labs/tactic-predictor/` needs no regeneration.

- Word and shape: `↛` "a dead end" (lab and static table), styled in the warning colour; the lab explains it as "Lean accepted it and the goals changed, but what is left is no closer to being closed", and shows the model's sentence.
- A lab whose model marks any dead end offers "a dead end" as a fifth prediction on every anchor, so its presence gives nothing away.
- 40-03: `TwoValues.json` marks `rw [h] at xs`; reveal a now says "The lab marks this move a dead end: Lean accepted it and the state changed, but the goal is no closer."
- Tests: `site/test/mastery-review.test.mjs` ("Tactic Predictor: a model marks a recorded progress as a dead end").
