<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-35 `./prove goals` at an `@at` anchor

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: the chapter's read-the-state READMEs work around it. Recorded 2026-12-02 by the chapter 35 fixer (round 1).

## Evidence

- `./prove goals math/chapters/35-limits/demos/TendstoUnfolds.lean` prints step lines and goal counts only ("1. line 40: intro ε hε  @s1  ->  1 goals"), not the states the README questions ask about.
- `./prove goals <file>:<line>` prints the state before and after the last tactic on that line. On a line with a nested `by`, that is the nested tactic: `./prove goals math/chapters/35-limits/demos/AboveEpsilon.lean:29` (anchor `a7`, `rw [one_div_lt (by positivity) hε]`) prints the state of `positivity` (goal `0 < ↑n + 1`), not of the `rw`.

## What the chapter does now

Each read-the-state README of chapter 35 gives the exact `./prove goals <file>:<line>` for the anchors its questions use. Where an anchor's line holds a nested `by`, the README points to the Infoview, or to the next line whose "before" state is the anchor's "after" state (35-01-st: line 30, the `sorry`). `examples/Bisection.lean` names `hab` on its own line so that the `apply` at `r1` has no nested `by`.

## Request

`./prove goals <file>@<anchor>` (or `:<line>` on an anchored line) prints the state before and after the anchored line's outermost tactic, the state the Proof Theater shows for that anchor. Once it lands, the READMEs switch to `@<anchor>`.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: see open-25-goals-anchor.md (`./prove goals <file>@<anchor>`, `--anchors`).

Chapter applied (fixer round 3, 2026-12-02): the six read-the-state READMEs and HINTS 35-04-st hint 3 use `./prove goals <file>@<anchor>` (and `--anchors` where several states are read); no line numbers remain. 01-st no longer sends the nested-`by` anchors to the Infoview: `@a5` to `@a7` print the outermost tactic's states.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done. No engine item open.
