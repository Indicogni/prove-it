<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 The Proof Theater source pane shows every comment

Status: open request (site owner: `site/build.mjs`, Proof Theater data). Recorded 2026-11-30 by the chapter 05 fixer, round 2.

## Evidence

The Proof Theater static view and its data carry `source`, the whole `.lean` file, so the learner sees the module docstring, every doc comment and every plain `--` comment, including the course markers `-- @at s1 -- @safe`. Round 2 found maintainer notes ("sidecar", "anchors", "a stand-in for the Tactic Predictor") and the answers to the lab's own prediction in the docstrings of `demos/NotGoalMoves.lean` and `examples/ClassicalMoves.lean`, and the axiom pins (`#print axioms` under `#guard_msgs`) at the end of `ClassicalMoves.lean`, which answer the lesson's IN YOUR EDITOR prediction.

## What chapter 05 did

Both docstrings are now in learner voice: they state the goal and the question, and no answer. Maintainer notes moved to `demos/NotGoalMoves.check.toml` as comments. The pins moved to `demos/ClassicalMovesAxioms.lean`, which copies the four theorems; lesson 05-06 quotes it only after the prediction.

## Request

Render course markers as badges and strip them from the source pane (see `open-05-engine-requests.md` §5.3), and either strip `#guard_msgs` blocks from the pane or let a model name the declarations it shows, so the pane cannot answer the prediction the lab asks for.
