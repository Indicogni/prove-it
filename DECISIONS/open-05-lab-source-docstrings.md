<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 The Proof Theater source pane shows every comment

Status: resolved (site owner, 2026-11-30). Recorded 2026-11-30 by the chapter 05 fixer, round 2.

## Evidence

The Proof Theater static view and its data carry `source`, the whole `.lean` file, so the learner sees the module docstring, every doc comment and every plain `--` comment, including the course markers `-- @at s1 -- @safe`. Round 2 found maintainer notes ("sidecar", "anchors", "a stand-in for the Tactic Predictor") and the answers to the lab's own prediction in the docstrings of `demos/NotGoalMoves.lean` and `examples/ClassicalMoves.lean`, and the axiom pins (`#print axioms` under `#guard_msgs`) at the end of `ClassicalMoves.lean`, which answer the lesson's IN YOUR EDITOR prediction.

## What chapter 05 did

Both docstrings are now in learner voice: they state the goal and the question, and no answer. Maintainer notes moved to `demos/NotGoalMoves.check.toml` as comments. The pins moved to `demos/ClassicalMovesAxioms.lean`, which copies the four theorems; lesson 05-06 quotes it only after the prediction.

## Request

Render course markers as badges and strip them from the source pane (see `open-05-engine-requests.md` §5.3), and either strip `#guard_msgs` blocks from the pane or let a model name the declarations it shows, so the pane cannot answer the prediction the lab asks for.

## Resolution (site owner, 2026-11-30)

- Course labels: every Lean line ending in `-- @at s1 -- @safe` (or `@choice`, or a bare `@at`) is shown without the comments, with a SAFE or CHOICE badge (word plus shape) beside the line. This holds in lesson fences, the Proof Theater source pane and its JSON `source`, `{{live}}` links and the browser versions of practice items; copy buttons copy the clean text (`site/lib/lean-highlight.mjs`, `stripLabels`, `highlightLabelled`). Line numbers in the pane stay those of the file.
- `#guard_msgs` pins: the pane leaves out the expected-message doc comment, the `#guard_msgs in` line and the command it guards, shows one "left out here" row in their place, and says below the pane that such lines are in the file (`guardedLines` in `site/build.mjs`). The chapter's move of the pins to `ClassicalMovesAxioms.lean` is no longer needed for the site, though it does no harm.

Verified: the six chapter 05 lessons carry 103 badges and no `@at`/`@safe`/`@choice` in any code box, copy text or theater data; tests in `site/test/lib.test.mjs` ("course labels: …") and `site/test/site.test.mjs` (the fixture page and theater data have no label comments).

Follow-up for the 05-01 owner: REASON says "The comments at the end of each line are course labels … `@choice` or `@safe` is its badge." On the page the comments are now badges; the sentence still describes the file the learner opens. Consider "In the file, each line ends in a course label that Lean ignores; the page shows it as a badge."

## Chapter applied (chapter 05, 2026-11-30)

The 05-01 sentence now says the page shows a badge and the file holds the course label. Nothing is committed.
